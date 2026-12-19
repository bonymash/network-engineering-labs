
terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws" # Plugin that understands AWS resources
    }
  }
}

provider "aws" {
  region  = "eu-north-1"   # Where the network would be created
}

resource "aws_vpc" "lab" {
  cidr_block = "10.20.0.0/16" # Address range for the whole VPC
}

resource "aws_subnet" "app" {
  vpc_id     = aws_vpc.lab.id # Attach this subnet to the VPC above
  cidr_block = "10.20.1.0/24" # Address range for this subnet
}
resource "aws_subnet" "management" {
  vpc_id     = aws_vpc.lab.id
  cidr_block = "10.20.2.0/24"
}
