resource "aws_sfn_state_machine" "this" {
  name     = "student-pipeline-orchestrator-new-abdullah"
  role_arn = var.role_arn

  definition = jsonencode({
    Comment = "Student Data Pipeline"
    StartAt = "IngestData"
    States = {
      IngestData = {
        Type = "Task"
        Resource = "arn:aws:states:::lambda:invoke"
        Parameters = { FunctionName = var.lambda_name }
        Next = "WaitForFile"
        Catch = [{ ErrorEquals = ["States.ALL"], Next = "NotifyFailure" }]
      }
      WaitForFile = { Type = "Wait", Seconds = 60, Next = "TransformToSilver" }
      TransformToSilver = {
        Type       = "Task"
        Resource   = "arn:aws:states:::glue:startJobRun.sync"
        Parameters = { JobName = var.glue_job_name }
        Next       = "TransformToGold"                     # was NotifySuccess
        Catch      = [{ ErrorEquals = ["States.ALL"], Next = "NotifyFailure" }]
      }

      TransformToGold = {
        Type       = "Task"
        Resource   = "arn:aws:states:::glue:startJobRun.sync"
        Parameters = { JobName = var.gold_job_name }
        Next       = "NotifySuccess"
        Catch      = [{ ErrorEquals = ["States.ALL"], Next = "NotifyFailure" }]
      }
      NotifySuccess = {
        Type = "Task"
        Resource = "arn:aws:states:::sns:publish"
        Parameters = { TopicArn = var.sns_topic_arn, Message = "Pipeline completed!" }
        End = true
      }
      NotifyFailure = {
        Type = "Task"
        Resource = "arn:aws:states:::sns:publish"
        Parameters = { TopicArn = var.sns_topic_arn, Message = "Pipeline FAILED!" }
        End = true
      }
    }
  })
}