variable "crawler_name" { type = string }
variable "s3_path" { type = string }
variable "database_name" { type = string }
variable "trigger_job_name" {
  type    = string
  default = ""
}
variable "role_arn" { type = string }
variable "table_prefix" {
  type    = string
  default = ""
}