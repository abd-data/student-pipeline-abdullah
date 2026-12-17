output "s3_bucket" { value = module.s3.bucket_name }
output "lambda_function" { value = module.lambda.function_name }
output "state_machine_arn" { value = module.step_functions.state_machine_arn }
output "bronze_to_silver_job" { value = module.bronze_to_silver.job_name }
output "silver_to_gold_job" { value = module.silver_to_gold.job_name }
output "crawler_name" { value = module.silver_crawler.crawler_name }
output "sns_topic" { value = module.sns.topic_arn }