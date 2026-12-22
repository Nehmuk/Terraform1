# ------------------------------------------------------------
# TERRAFORM AWS PROJECT
# Region: Seoul (ap-northeast-2)
# Availability Zone: ap-northeast-2a
#
# Resources:
# VPC
# Internet Gateway
# Public and Private Subnets
# NAT Gateway
# Elastic IP
# Public and Private Route Tables
# Security Groups
# Public and Private EC2 Instances
# ------------------------------------------------------------


# ------------------------------------------------------------
# 1. AWS PROVIDER
# ------------------------------------------------------------

provider "aws" {
  region = var.region
}


# ------------------------------------------------------------
# 2. VARIABLES
# ------------------------------------------------------------

variable "region" {
  description = "AWS Region"
  type        = string
  default     = "ap-northeast-2"
}

variable "az" {
  description = "Availability Zone"
  type        = string
  default     = "ap-northeast-2a"
}

variable "key_name" {
  description = "AWS key pair for public instance"
  type        = string
  default     = "my-public-key"
}

variable "private_key_name" {
  description = "AWS key pair for private instance"
  type        = string
  default     = "my-private-key"
}

variable "my_ip" {
  description = "Public IP allowed to SSH"
  type        = string
  default     = "0.0.0.0/0"
}


# ------------------------------------------------------------
# 3. CREATE VPC
# ------------------------------------------------------------

resource "aws_vpc" "lab_example" {

  cidr_block = "10.0.0.0/16"

  instance_tenancy = "default"

  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "neha-vpc"
  }
}


# ------------------------------------------------------------
# 4. CREATE INTERNET GATEWAY
# ------------------------------------------------------------

resource "aws_internet_gateway" "igw" {

  vpc_id = aws_vpc.lab_example.id

  tags = {
    Name = "neha-igw"
  }
}


# ------------------------------------------------------------
# 5. CREATE PUBLIC SUBNET
# ------------------------------------------------------------

resource "aws_subnet" "public" {

  vpc_id = aws_vpc.lab_example.id

  cidr_block = "10.0.1.0/24"

  availability_zone = var.az

  map_public_ip_on_launch = true

  tags = {
    Name = "neha-public-subnet"
  }
}


# ------------------------------------------------------------
# 6. CREATE PRIVATE SUBNET
# ------------------------------------------------------------

resource "aws_subnet" "private" {

  vpc_id = aws_vpc.lab_example.id

  cidr_block = "10.0.2.0/24"

  availability_zone = var.az

  map_public_ip_on_launch = false

  tags = {
    Name = "neha-private-subnet"
  }
}


# ------------------------------------------------------------
# 7. CREATE ELASTIC IP
# ------------------------------------------------------------

resource "aws_eip" "nat_eip" {

  domain = "vpc"

  tags = {
    Name = "neha-nat-eip"
  }
}


# ------------------------------------------------------------
# 8. CREATE NAT GATEWAY
# ------------------------------------------------------------

resource "aws_nat_gateway" "nat" {

  allocation_id = aws_eip.nat_eip.id

  subnet_id = aws_subnet.public.id

  depends_on = [
    aws_internet_gateway.igw
  ]

  tags = {
    Name = "neha-nat-gateway"
  }
}


# ------------------------------------------------------------
# 9. CREATE PUBLIC ROUTE TABLE
# ------------------------------------------------------------

resource "aws_route_table" "public_rt" {

  vpc_id = aws_vpc.lab_example.id

  route {
    cidr_block = "0.0.0.0/0"

    gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    Name = "neha-public-route-table"
  }
}


# ------------------------------------------------------------
# 10. CREATE PRIVATE ROUTE TABLE
# ------------------------------------------------------------

resource "aws_route_table" "private_rt" {

  vpc_id = aws_vpc.lab_example.id

  route {
    cidr_block = "0.0.0.0/0"

    nat_gateway_id = aws_nat_gateway.nat.id
  }

  tags = {
    Name = "neha-private-route-table"
  }
}


# ------------------------------------------------------------
# 11. PUBLIC ROUTE TABLE ASSOCIATION
# ------------------------------------------------------------

resource "aws_route_table_association" "public_assoc" {

  subnet_id = aws_subnet.public.id

  route_table_id = aws_route_table.public_rt.id
}


# ------------------------------------------------------------
# 12. PRIVATE ROUTE TABLE ASSOCIATION
# ------------------------------------------------------------

resource "aws_route_table_association" "private_assoc" {

  subnet_id = aws_subnet.private.id

  route_table_id = aws_route_table.private_rt.id
}


# ------------------------------------------------------------
# 13. PUBLIC SECURITY GROUP
# ------------------------------------------------------------

resource "aws_security_group" "public_sg" {

  name = "neha-public-sg"

  description = "Allow SSH to public instance"

  vpc_id = aws_vpc.lab_example.id

  ingress {
    description = "SSH access"

    from_port = 22

    to_port = 22

    protocol = "tcp"

    cidr_blocks = [var.my_ip]
  }

  egress {
    from_port = 0

    to_port = 0

    protocol = "-1"

    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "neha-public-sg"
  }
}


# ------------------------------------------------------------
# 14. PRIVATE SECURITY GROUP
# ------------------------------------------------------------

resource "aws_security_group" "private_sg" {

  name = "neha-private-sg"

  description = "Allow SSH from public instance"

  vpc_id = aws_vpc.lab_example.id

  ingress {
    description = "SSH from bastion host"

    from_port = 22

    to_port = 22

    protocol = "tcp"

    security_groups = [
      aws_security_group.public_sg.id
    ]
  }

  egress {
    from_port = 0

    to_port = 0

    protocol = "-1"

    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "neha-private-sg"
  }
}


# ------------------------------------------------------------
# 15. UBUNTU 24.04 AMI
# ------------------------------------------------------------

data "aws_ami" "ubuntu" {

  most_recent = true

  owners = ["099720109477"]

  filter {
    name = "name"

    values = [
      "ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"
    ]
  }

  filter {
    name = "virtualization-type"

    values = ["hvm"]
  }
}


# ------------------------------------------------------------
# 16. CREATE PUBLIC EC2 INSTANCE
# ------------------------------------------------------------

resource "aws_instance" "public_instance" {

  ami = data.aws_ami.ubuntu.id

  instance_type = "t3.micro"

  subnet_id = aws_subnet.public.id

  vpc_security_group_ids = [
    aws_security_group.public_sg.id
  ]

  key_name = var.key_name

  associate_public_ip_address = true

  tags = {
    Name = "neha-public-instance"
  }
}


# ------------------------------------------------------------
# 17. CREATE PRIVATE EC2 INSTANCE
# ------------------------------------------------------------

resource "aws_instance" "private_instance" {

  ami = data.aws_ami.ubuntu.id

  instance_type = "t3.micro"

  subnet_id = aws_subnet.private.id

  vpc_security_group_ids = [
    aws_security_group.private_sg.id
  ]

  key_name = var.private_key_name

  associate_public_ip_address = false

  tags = {
    Name = "neha-private-instance"
  }
}


# ------------------------------------------------------------
# 18. OUTPUTS
# ------------------------------------------------------------

output "vpc_id" {
  value = aws_vpc.lab_example.id
}

output "public_subnet_id" {
  value = aws_subnet.public.id
}

output "private_subnet_id" {
  value = aws_subnet.private.id
}

output "nat_gateway_id" {
  value = aws_nat_gateway.nat.id
}

output "public_instance_ip" {
  value = aws_instance.public_instance.public_ip
}

output "private_instance_ip" {
  value = aws_instance.private_instance.private_ip
}

output "public_instance_id" {
  value = aws_instance.public_instance.id
}

output "private_instance_id" {
  value = aws_instance.private_instance.id
}
