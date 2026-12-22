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

variable "vpc_cidr" {
  description = "VPC CIDR Block"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  description = "Public Subnet CIDR"
  type        = string
  default     = "10.0.1.0/24"
}

variable "private_subnet_cidr" {
  description = "Private Subnet CIDR"
  type        = string
  default     = "10.0.2.0/24"
}

variable "instance_type" {
  description = "EC2 Instance Type"
  type        = string
  default     = "t3.micro"
}

variable "key_name" {
  description = "Public EC2 Key Pair"
  type        = string
  default     = "my-public-key"
}

variable "private_key_name" {
  description = "Private EC2 Key Pair"
  type        = string
  default     = "my-private-key"
}

variable "my_ip" {
  description = "Allowed SSH IP"
  type        = string
  default     = "YOUR_PUBLIC_IP/32"
}
