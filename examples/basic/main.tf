module "naming" {
  source = "../.."

  project     = "checkout-api"
  environment = "staging"
}

output "resource_name" {
  value = module.naming.resource_name
}
