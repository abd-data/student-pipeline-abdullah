resource "aws_cloudwatch_event_rule" "schedule" {
  name                = "daily-pipeline-run-abdullah"
  description         = "Run student pipeline daily"
  schedule_expression = var.schedule
}

resource "aws_cloudwatch_event_target" "sfn" {
  rule     = aws_cloudwatch_event_rule.schedule.name
  arn      = var.target_arn
  role_arn = var.role_arn
}