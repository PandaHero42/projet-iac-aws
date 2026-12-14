terraform {
  backend "s3" {
    bucket  = "heh-tfstate-dev-fp26"
    key     = "application/terraform.tfstate"
    region  = "us-east-1"
    encrypt = true
  }
}