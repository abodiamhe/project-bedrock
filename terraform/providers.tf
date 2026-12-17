terraform {
  required_version = ">= 1.11"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

locals {
  emulator_url = "https://127.0.0.1:9297"
  emulator_dir = pathexpand("~/.aws/emulator/9297")
  # emulator_services = ["ec2", "eks", "ecr", "elasticache", "iam", "secretsmanager", "sts"]
}

provider "aws" {
  region = var.region

  default_tags {
    tags = {
      Project = "barakat-2026-capstone"
    }
  }

  #------ Emulator-only settings. null means "unset", so the provider behaves normally------
  # contains certificates used to verify the identity of a server during HTTPS communication
  custom_ca_bundle = var.use_emulator ? "${local.emulator_dir}/ca.pem" : null
  # contains the credentials used to authenticate with AWS services
  shared_credentials_files    = var.use_emulator ? ["${local.emulator_dir}/emulator_credentials"] : null
  skip_credentials_validation = var.use_emulator ? true : null
  skip_metadata_api_check     = var.use_emulator ? true : null
  skip_region_validation      = var.use_emulator ? true : null

  # tells terraform to use the emulator endpoints instead of the real AWS endpoints
  dynamic "endpoints" {
    # one endpoints block is created if use_emulator is true, otherwise no endpoints block is created
    for_each = var.use_emulator ? [1] : []
    content {
      ec2            = local.emulator_url
      eks            = local.emulator_url
      ecr            = local.emulator_url
      elasticache    = local.emulator_url
      iam            = local.emulator_url
      secretsmanager = local.emulator_url
      sts            = local.emulator_url
    }
  }
}