terraform {
  required_version = ">= 1.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

# Provider - Mumbai
provider "aws" {
  region = "ap-south-1"
  alias  = "Mumbai"
}

# Security Group
resource "aws_security_group" "Trend_mumbai_sg" {
  name        = "Trend_mumbai_sg"
  description = "Allow SSH and HTTP traffic"
  provider    = aws.Mumbai

  tags = {
    Name = "Trend_mumbai"
  }

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "TCP"
    from_port   = 3000
    to_port     = 3000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# EC2 Trend server in Mumbai Region
resource "aws_instance" "Trend_mumbai" {
  provider               = aws.Mumbai
  ami                    = "ami-0cd977c8141478382"
  instance_type          = "t3.micro"
  key_name               = "DevOps_06_05_2026"
  vpc_security_group_ids = [aws_security_group.Trend_mumbai_sg.id]

  tags = {
    Name = "Trend-Project"
  }
}
