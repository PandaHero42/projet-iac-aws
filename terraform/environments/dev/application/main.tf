terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.region
}

# Le state de network existe-t-il deja dans le bucket ? (nouvel environnement = non)
data "aws_s3_objects" "network_state" {
  bucket = var.state_bucket
  prefix = "network/terraform.tfstate"
}

# Lit les sorties du composant network seulement si son state existe
data "terraform_remote_state" "network" {
  count   = length(data.aws_s3_objects.network_state.keys) > 0 ? 1 : 0
  backend = "s3"
  config = {
    bucket = var.state_bucket
    key    = "network/terraform.tfstate"
    region = var.region
  }
}

# Valeurs factices si network n'est pas (encore) deploye : le plan CI passe quand meme.
# En CD, network est applique avant application, donc les vraies valeurs sont lues.
locals {
  vpc_id    = try(data.terraform_remote_state.network[0].outputs.vpc_id, "vpc-00000000000000000")
  subnet_id = try(data.terraform_remote_state.network[0].outputs.public_subnet_ids[0], "subnet-00000000000000000")
}

module "application" {
  source = "../../../modules/application"

  project       = var.project
  env           = var.env
  instance_type = var.instance_type
  vpc_id        = local.vpc_id
  subnet_id     = local.subnet_id # us-east-1a
}