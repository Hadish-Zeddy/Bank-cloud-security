terraform {
  backend "s3" {
    bucket         = "REPLACE_WITH_TFSTATE_BUCKET"
    key            = "prod/gateway-platform/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "REPLACE_WITH_TFLOCK_TABLE"
  }
}