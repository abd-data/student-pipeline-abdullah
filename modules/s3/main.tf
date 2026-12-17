resource "aws_s3_bucket" "data_lake" {
  bucket        = var.bucket_name
  force_destroy = true
  tags = { Project = "student-pipeline-abdullah" }
}

resource "aws_s3_bucket_notification" "eventbridge" {
  bucket      = aws_s3_bucket.data_lake.id
  eventbridge = true
}