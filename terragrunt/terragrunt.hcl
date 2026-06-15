generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
provider "aws" {
  region = "eu-central-1"

  default_tags {
    tags = {
      Environment = "test-task"
      ManagedBy   = "terragrunt"
      Owner       = "denysvelychko"
    }
  }
}
EOF
}