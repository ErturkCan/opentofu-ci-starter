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
