
# ---------------------------------------------
# AWS Configuration
# ---------------------------------------------

variable "aws_region" {
  description = "AWS deployment region"
  type        = string
}

variable "aws_account_id" {
  description = "Target AWS account ID"
  type        = string

  validation {
    condition     = can(regex("^[0-9]{12}$", var.aws_account_id))
    error_message = "AWS account ID must contain 12 digits."
  }
}

# ---------------------------------------------
# Project Configuration
# ---------------------------------------------

variable "project" {
  description = "Project name"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
}

# ---------------------------------------------
# EC2 Configuration
# ---------------------------------------------

variable "instance_type" {
  description = "SonarQube EC2 instance type"
  type        = string
  default     = "c7i-flex.large"
}

variable "root_volume_size" {
  description = "Root EBS volume size in GiB"
  type        = number
  default     = 30
}

variable "key_name" {
  description = "Existing SonarQube EC2 key pair"
  type        = string
}

# ---------------------------------------------
# DNS Configuration
# ---------------------------------------------

variable "domain_name" {
  description = "Route53 public hosted zone"
  type        = string
  default     = "optimusprime.uno"
}
