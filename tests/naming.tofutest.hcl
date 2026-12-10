mock_provider "random" {
  mock_resource "random_string" {
    defaults = {
      result = "abc123"
    }
  }
}

run "default_environment" {
  command = apply

  variables {
    project = "checkout-api"
  }

  assert {
    condition     = output.resource_name == "checkout-api-dev-abc123"
    error_message = "The generated name should include the project, default environment, and mocked suffix."
  }
}

run "explicit_environment" {
  command = apply

  variables {
    project     = "checkout-api"
    environment = "staging"
  }

  assert {
    condition     = output.resource_name == "checkout-api-staging-abc123"
    error_message = "The generated name should use the explicitly requested environment."
  }
}

run "rejects_invalid_project" {
  command = plan

  variables {
    project = "Checkout_API"
  }

  expect_failures = [var.project]
}

run "accepts_name_at_configured_limit" {
  command = apply

  variables {
    project         = "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
    environment     = "prod"
    max_name_length = 63
  }

  assert {
    condition     = length(output.resource_name) == 63
    error_message = "A name exactly at the configured limit should be accepted."
  }
}

run "rejects_name_over_configured_limit_at_plan_time" {
  command = plan

  variables {
    project         = "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
    environment     = "prod"
    max_name_length = 63
  }

  expect_failures = [random_string.suffix]
}

run "rejects_fractional_name_limit" {
  command = plan

  variables {
    project         = "checkout-api"
    max_name_length = 63.5
  }

  expect_failures = [var.max_name_length]
}
