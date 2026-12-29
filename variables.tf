variable "region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "account_id" {
  description = "AWS account ID. Terraform refuses to run against any other account."
  type        = string
  default     = "739275465833"
}

variable "aws_profile" {
  description = "AWS CLI profile for local runs. Leave null in CI."
  type        = string
  default     = null
}
