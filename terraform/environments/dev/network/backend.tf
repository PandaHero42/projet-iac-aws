# Le state de ce composant est stocké dans S3, pas en local
terraform {
  backend "s3" {
    bucket  = "heh-tfstate-dev-fp26"
    key     = "network/terraform.tfstate" # un fichier d'état par composant
    region  = "us-east-1"
    encrypt = true
  }
}