variable "schedule" { default = "rate(1 day)" }
variable "target_arn" { type = string }
variable "role_arn" { type = string }