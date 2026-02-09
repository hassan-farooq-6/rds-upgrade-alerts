variable "aws_region" {
  description = "The AWS region to deploy resources in"
  type        = string
  default     = "us-east-1"
}

variable "alert_email" {
  description = "The email address to receive upgrade notifications"
  type        = string
  default     = "hassanfarooq2190@gmail.com"
}

variable "db_name" {
  description = "The name of the test database identifier"
  type        = string
  default     = "rds-alert-test-db-v2" 
}