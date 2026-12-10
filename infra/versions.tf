terraform {
  required_version = ">= 1.5.0"

   backend "s3" {
    bucket       = "s3-marcelo-794196173640"
    key          = "familyshield/dev/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    archive = {
      source  = "hashicorp/archive"
      version = "~> 2.4"
    }
  }
}