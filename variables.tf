variable "test_user_email" {
  description = "Email address for the Cognito test user"
  type        = string
}

variable "test_user_password" {
  description = "Temporary password for the Cognito test user (must meet pool policy)"
  type        = string
  sensitive   = true
}

variable "github_repo" {
  description = "Full GitHub repo URL, e.g. https://github.com/youruser/aws-assessment"
  type        = string
}

variable "sns_topic_arn" {
  description = "Unleash Live verification SNS topic ARN"
  type        = string
  default     = "arn:aws:sns:us-east-1:637226132752:Candidate-Verification-Topic"
}

variable "project" {
  description = "Project tag applied to all resources"
  type        = string
  default     = "unleash-live-assessment"
}
