variable "project" {
  description = "Lowercase project slug, for example checkout-api."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9]*(-[a-z0-9]+)*$", var.project))
    error_message = "Use lowercase letters, digits, and single hyphens. Start with a letter."
  }
}

variable "environment" {
  description = "Environment segment in the generated resource name."
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Use dev, staging, or prod."
  }
}

resource "random_string" "suffix" {
  length  = 6
  lower   = true
  numeric = true
  upper   = false
  special = false
}

output "resource_name" {
  description = "Project and environment with a six-character suffix."
  value       = "${var.project}-${var.environment}-${random_string.suffix.result}"
}
