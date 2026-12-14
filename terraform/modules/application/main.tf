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
  ami                         = data.aws_ami.al2023.id
  instance_type               = var.instance_type
  subnet_id                   = var.subnet_id
  vpc_security_group_ids      = [aws_security_group.web.id]
  associate_public_ip_address = true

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