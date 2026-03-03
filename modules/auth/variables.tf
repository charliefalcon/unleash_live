variable "test_user_email" {
  description = "Email address for the pre-seeded Cognito test user"
  type        = string
}

variable "test_user_password" {
  description = "Temporary password for the test user"
  type        = string
  sensitive   = true
}

variable "project" {
  description = "Project tag value"
  type        = string
  default     = "unleash-live-assessment"
}
