# configuring terraform to store the state in S3 bucket
terraform {
  backend "s3" {
    bucket       = "bedrock-tfstate-bar260110"
    key          = "project-bedrock/terraform.tfstate"
    region       = "us-east-1"
    use_lockfile = true
    encrypt      = true
  }
}