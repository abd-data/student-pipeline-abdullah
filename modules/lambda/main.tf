data "archive_file" "lambda_zip" {
  type        = "zip"
  source_dir  = "${path.module}/scripts"
  output_path = "${path.module}/lambda.zip"
}

resource "aws_lambda_function" "this" {
  filename         = data.archive_file.lambda_zip.output_path
  source_code_hash = data.archive_file.lambda_zip.output_base64sha256
  function_name    = var.function_name
  role             = var.role_arn
  handler          = "app.lambda_handler"
  runtime          = "python3.12"
  timeout          = var.timeout

  environment {
    variables = {
      API_BASE_URL = var.api_base_url
      S3_BUCKET    = var.bucket_name
    }
  }
}