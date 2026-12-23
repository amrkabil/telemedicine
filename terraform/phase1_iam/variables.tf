variable "aws_region" {
  description = "AWS region for the telemedicine platform"
  type        = string
  default     = "eu-central-1"
}

variable "budget_limit_usd" {
  description = "Monthly AWS budget limit in USD (set safely inside $12.53 USD lab credits)"
  type        = number
  default     = 10
}

variable "alert_email" {
  description = "Email address for AWS Budget alerts (50%, 80%, 100%)"
  type        = string
  default     = "student-team@example.com"
}
