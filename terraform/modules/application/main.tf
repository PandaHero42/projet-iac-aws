locals {
  name = "${var.project}-${var.env}"
}

# Image Amazon Linux 2023 la plus récente
data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023*-x86_64"]
  }
}

# Security group : HTTP uniquement en entrée, pas de SSH
resource "aws_security_group" "web" {
  #checkov:skip=CKV_AWS_260:Serveur web public, HTTP depuis Internet exige par l'architecture
  #checkov:skip=CKV_AWS_382:Sortie Internet necessaire pour installer Nginx (dnf)
  name        = "${local.name}-web-sg"
  description = "HTTP uniquement"
  vpc_id      = var.vpc_id

  ingress {
    description = "HTTP depuis partout"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Tout le trafic sortant"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${local.name}-web-sg"
  }
}

# Serveur web Nginx dans le premier subnet public (us-east-1a)
resource "aws_instance" "web" {
  #checkov:skip=CKV_AWS_88:IP publique exigee par l'architecture (serveur web accessible)
  #checkov:skip=CKV2_AWS_41:Pas de role IAM necessaire, et IAM limite dans le Learner Lab
  ami                         = data.aws_ami.al2023.id
  instance_type               = var.instance_type
  subnet_id                   = var.subnet_id
  vpc_security_group_ids      = [aws_security_group.web.id]
  associate_public_ip_address = true
  monitoring                  = true # CKV_AWS_126 : monitoring détaillé
  ebs_optimized               = true # CKV_AWS_135

  # CKV_AWS_79 : impose IMDSv2 (jeton obligatoire pour les métadonnées)
  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  # CKV_AWS_8 : disque racine chiffré
  root_block_device {
    encrypted = true
  }

  user_data = templatefile("${path.module}/templates/user_data.sh.tpl", {
    project = var.project
    env     = var.env
  })

  tags = {
    Name        = "${local.name}-web"
    Project     = var.project
    Environment = var.env
  }
}