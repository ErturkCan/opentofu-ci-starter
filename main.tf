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

variable "max_name_length" {
  description = "Optional maximum length of the generated name, including the environment and suffix."
  type        = number
  default     = null

  validation {
    condition     = var.max_name_length == null ? true : var.max_name_length > 0 && floor(var.max_name_length) == var.max_name_length
    error_message = "Use a positive whole number for max_name_length."
  }
}

locals {
  name_prefix   = "${var.project}-${var.environment}"
  suffix_length = 6
  name_length   = length(local.name_prefix) + 1 + local.suffix_length
  name_limit    = coalesce(var.max_name_length, local.name_length)
}

resource "random_string" "suffix" {
  length  = local.suffix_length
  lower   = true
  numeric = true
  upper   = false
  special = false

  lifecycle {
    precondition {
      condition     = local.name_length <= local.name_limit
      error_message = "The generated name is ${local.name_length} characters long, exceeding max_name_length (${local.name_limit}). Shorten project by at least ${local.name_length - local.name_limit} characters or raise the limit."
    }
  }
}

output "resource_name" {
  description = "Project and environment with a six-character suffix."
  value       = "${local.name_prefix}-${random_string.suffix.result}"
}
