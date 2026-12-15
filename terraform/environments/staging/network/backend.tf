terraform {
  backend "s3" {
    bucket  = "heh-tfstate-staging-fp26"
    key     = "network/terraform.tfstate"
    region  = "us-east-1"
    encrypt = true
  }
}