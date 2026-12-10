provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project   = "familyshield"
      Owner     = var.owner
      ManagedBy = "terraform"
    }
  }
}