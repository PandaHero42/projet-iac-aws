terraform {
  backend "s3" {
    bucket  = "heh-tfstate-prod-fp26"
    key     = "application/terraform.tfstate"
    region  = "us-east-1"
    encrypt = true
  }
}