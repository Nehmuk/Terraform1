# ------------------------------------------------------------
# AWS TERRAFORM PROJECT
# Region: Seoul
# VPC, IGW, NAT, Subnets, Route Tables, EC2
# ------------------------------------------------------------


# 1. AWS PROVIDER

provider "aws" {
  region = var.region
}


# 2. CREATE VPC

resource "aws_vpc" "lab_example" {

  cidr_block = var.vpc_cidr

  instance_tenancy = "default"

  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "neha-vpc"
  }
}


# 3. INTERNET GATEWAY

resource "aws_internet_gateway" "igw" {

  vpc_id = aws_vpc.lab_example.id

  tags = {
    Name = "neha-igw"
  }
}


# 4. PUBLIC SUBNET

resource "aws_subnet" "public" {

  vpc_id = aws_vpc.lab_example.id

  cidr_block = var.public_subnet_cidr

  availability_zone = var.az

  map_public_ip_on_launch = true

  tags = {
    Name = "neha-public-subnet"
  }
}


# 5. PRIVATE SUBNET

resource "aws_subnet" "private" {

  vpc_id = aws_vpc.lab_example.id

  cidr_block = var.private_subnet_cidr

  availability_zone = var.az

  map_public_ip_on_launch = false

  tags = {
    Name = "neha-private-subnet"
  }
}


# 6. ELASTIC IP FOR NAT GATEWAY

resource "aws_eip" "nat_eip" {

  domain = "vpc"

  tags = {
    Name = "neha-nat-eip"
  }
}


# 7. NAT GATEWAY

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


# 8. PUBLIC ROUTE TABLE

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


# 9. PRIVATE ROUTE TABLE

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


# 10. PUBLIC ROUTE TABLE ASSOCIATION

resource "aws_route_table_association" "public_assoc" {

  subnet_id = aws_subnet.public.id

  route_table_id = aws_route_table.public_rt.id
}


# 11. PRIVATE ROUTE TABLE ASSOCIATION

resource "aws_route_table_association" "private_assoc" {

  subnet_id = aws_subnet.private.id

  route_table_id = aws_route_table.private_rt.id
}


# 12. PUBLIC SECURITY GROUP

resource "aws_security_group" "public_sg" {

  name = "neha-public-sg"

  description = "Allow SSH from my IP"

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


# 13. PRIVATE SECURITY GROUP

resource "aws_security_group" "private_sg" {

  name = "neha-private-sg"

  description = "Allow SSH from public instance"

  vpc_id = aws_vpc.lab_example.id

  ingress {
    description = "SSH from public instance"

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


# 14. UBUNTU 24.04 AMI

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


# 15. PUBLIC EC2 INSTANCE

resource "aws_instance" "public_instance" {

  ami = data.aws_ami.ubuntu.id

  instance_type = var.instance_type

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


# 16. PRIVATE EC2 INSTANCE

resource "aws_instance" "private_instance" {

  ami = data.aws_ami.ubuntu.id

  instance_type = var.instance_type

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


# 17. OUTPUTS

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
