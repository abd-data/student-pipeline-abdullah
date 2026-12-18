# ── S3 Data Lake ──
module "s3" {
  source      = "./modules/s3"
  bucket_name = var.bucket_name
}

# ── SNS Notifications ──
module "sns" {
  source = "./modules/sns"
  email  = var.notification_email
}

# ── IAM Roles ──
module "iam" {
  source        = "./modules/iam"
  project_name  = var.project_name
  bucket_arn    = module.s3.bucket_arn
  sns_topic_arn = module.sns.topic_arn
}

# ── Lambda (Ingest) ──
module "lambda" {
  source       = "./modules/lambda"
  role_arn     = module.iam.lambda_role_arn
  bucket_name  = var.bucket_name
  api_base_url = var.api_base_url
}

# ── Glue ETL Jobs (called TWICE!) ──
module "bronze_to_silver" {
  source          = "./modules/glue-job"
  job_name        = "bronze-to-silver-abdullah"
  script_filename = "bronze_to_silver.py"
  role_arn        = module.iam.glue_role_arn
  bucket_name     = module.s3.bucket_name 
}

module "silver_to_gold" {
  source          = "./modules/glue-job"
  job_name        = "silver-to-gold-abdullah"
  script_filename = "silver_to_gold.py"
  role_arn        = module.iam.glue_role_arn
  bucket_name     = module.s3.bucket_name 
}

# ── Glue Crawler ──
module "silver_crawler" {
  source           = "./modules/glue-crawler"
  crawler_name     = "silver-students-crawler-abdullah"
  s3_path          = "s3://${var.bucket_name}/silver/students/"
  database_name    = "student_pipeline_db_abdullah_new"
  table_prefix     = "silver_"
  role_arn         = module.iam.glue_role_arn
  trigger_job_name = module.bronze_to_silver.job_name
}

# ── Step Functions ──
module "step_functions" {
  source        = "./modules/step-functions"
  role_arn      = module.iam.sfn_role_arn
  lambda_name   = module.lambda.function_name
  glue_job_name = module.bronze_to_silver.job_name
  gold_job_name = module.silver_to_gold.job_name
  sns_topic_arn = module.sns.topic_arn
}

# ── EventBridge Schedule ──
module "eventbridge" {
  source     = "./modules/eventbridge"
  schedule   = "rate(1 day)"
  target_arn = module.step_functions.state_machine_arn
  role_arn   = module.iam.eventbridge_role_arn
}