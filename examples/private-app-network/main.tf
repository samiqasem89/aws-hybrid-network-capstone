terraform {
  required_version = ">= 1.5"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

variable "region" {
  description = "AWS region for the example VPC."
  type        = string
  default     = "us-east-2"
}

provider "aws" {
  region = var.region
}

resource "aws_vpc" "demo" {
  cidr_block           = "10.80.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags                 = { Name = "portfolio-private-app" }
}

resource "aws_subnet" "private" {
  for_each = {
    client = "10.80.10.0/24"
    app    = "10.80.20.0/24"
  }

  vpc_id                  = aws_vpc.demo.id
  cidr_block              = each.value
  map_public_ip_on_launch = false
  tags                    = { Name = "portfolio-${each.key}" }
}

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.demo.id
}

resource "aws_route_table_association" "private" {
  for_each = aws_subnet.private

  subnet_id      = each.value.id
  route_table_id = aws_route_table.private.id
}

resource "aws_security_group" "client" {
  name_prefix = "portfolio-authorized-"
  description = "Identity for the authorized client"
  vpc_id      = aws_vpc.demo.id
}

resource "aws_security_group" "app" {
  name_prefix = "portfolio-app-"
  description = "Accept HTTPS only from the authorized client"
  vpc_id      = aws_vpc.demo.id
}

resource "aws_vpc_security_group_ingress_rule" "app_https" {
  security_group_id            = aws_security_group.app.id
  referenced_security_group_id = aws_security_group.client.id
  ip_protocol                  = "tcp"
  from_port                    = 443
  to_port                      = 443
}

resource "aws_vpc_security_group_egress_rule" "client_https" {
  security_group_id            = aws_security_group.client.id
  referenced_security_group_id = aws_security_group.app.id
  ip_protocol                  = "tcp"
  from_port                    = 443
  to_port                      = 443
}

output "subnet_ids" {
  value = { for name, subnet in aws_subnet.private : name => subnet.id }
}

output "security_group_ids" {
  value = {
    authorized_client = aws_security_group.client.id
    application       = aws_security_group.app.id
  }
}
