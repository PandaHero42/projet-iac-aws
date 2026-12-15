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

locals {
  name = "${var.project}-${var.env}" # ex : heh-dev
}

# Module VPC officiel : VPC + subnets + IGW + NAT + tables de routage
module "vpc" {
  #checkov:skip=CKV_TF_1:Module officiel du Terraform Registry, epingle par version (pas une source Git)
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 5.0"

  name = local.name
  cidr = var.vpc_cidr
  azs  = var.azs

  # cidrsubnet(10.10.0.0/16, 8, 101) = 10.10.101.0/24
  public_subnets  = [cidrsubnet(var.vpc_cidr, 8, 101), cidrsubnet(var.vpc_cidr, 8, 102)]
  private_subnets = [cidrsubnet(var.vpc_cidr, 8, 1), cidrsubnet(var.vpc_cidr, 8, 2)]

  enable_dns_hostnames = true
  enable_dns_support   = true

  # true  = 1 seul NAT partagé (dev, staging)
  # false = 1 NAT par zone (prod)
  enable_nat_gateway     = true
  single_nat_gateway     = var.single_nat_gateway
  one_nat_gateway_per_az = !var.single_nat_gateway

  tags = {
    Project     = var.project
    Environment = var.env
  }
}