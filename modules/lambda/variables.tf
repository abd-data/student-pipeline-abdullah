variable "function_name" { default = "call-student-api-abdullah" }
variable "role_arn" { type = string }
variable "bucket_name" { type = string }
variable "api_base_url" { type = string }
variable "timeout" { default = 30 }