resource "aws_glue_catalog_database" "this" {
  name = var.database_name
}

resource "aws_glue_crawler" "this" {
  name          = var.crawler_name
  role          = var.role_arn
  database_name = aws_glue_catalog_database.this.name
  table_prefix  = var.table_prefix

  s3_target {
    path = var.s3_path
  }
}

# Conditional trigger — only created if trigger_job_name is set
resource "aws_glue_trigger" "after_job" {
  count   = var.trigger_job_name != "" ? 1 : 0
  name    = "${var.crawler_name}-trigger"
  type    = "CONDITIONAL"
  enabled = true

  actions {
    crawler_name = aws_glue_crawler.this.name
  }

  predicate {
    conditions {
      job_name = var.trigger_job_name
      state    = "SUCCEEDED"
    }
  }
}