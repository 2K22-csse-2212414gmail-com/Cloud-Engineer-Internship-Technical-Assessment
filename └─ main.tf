terraform {
region = var.region
}


variable "region" { default = "ap-south-1" }
variable "resource_prefix" { description = "Prefix: FirstName_LastName" }


resource "aws_vpc" "main" {
cidr_block = "10.0.0.0/16"
tags = { Name = "${var.resource_prefix}_vpc" }
}


# Public subnets
resource "aws_subnet" "public_a" {
vpc_id = aws_vpc.main.id
cidr_block = "10.0.1.0/24"
availability_zone = data.aws_availability_zones.available.names[0]
map_public_ip_on_launch = true
tags = { Name = "${var.resource_prefix}_public_a" }
}


resource "aws_subnet" "public_b" {
vpc_id = aws_vpc.main.id
cidr_block = "10.0.2.0/24"
availability_zone = data.aws_availability_zones.available.names[1]
map_public_ip_on_launch = true
tags = { Name = "${var.resource_prefix}_public_b" }
}


# Private subnets
resource "aws_subnet" "private_a" {
vpc_id = aws_vpc.main.id
cidr_block = "10.0.3.0/24"
availability_zone = data.aws_availability_zones.available.names[0]
tags = { Name = "${var.resource_prefix}_private_a" }
}


resource "aws_subnet" "private_b" {
vpc_id = aws_vpc.main.id
cidr_block = "10.0.4.0/24"
availability_zone = data.aws_availability_zones.available.names[1]
tags = { Name = "${var.resource_prefix}_private_b" }
}


# IGW
resource "aws_internet_gateway" "igw" {
vpc_id = aws_vpc.main.id
tags = { Name = "${var.resource_prefix}_igw" }
}


# Route table for public
resource "aws_route_table" "public" {
vpc_id = aws_vpc.main.id
route { cidr_block = "0.0.0.0/0" gateway_id = aws_internet_gateway.igw.id }
tags = { Name = "${var.resource_prefix}_public_rt" }
}


resource "aws_route_table_association" "pub_a" { subnet_id = aws_subnet.public_a.id; route_table_id = aws_route_table.public.id }
resource "aws_route_table_association" "pub_b" { subnet_id = aws_subnet.public_b.id; route_table_id = aws_route_table.public.id }


# EIP + NAT Gateway
resource "aws_eip" "nat_eip" { vpc = true }
resource "aws_nat_gateway" "nat" {
allocation_id = aws_eip.nat_eip.id
subnet_id = aws_subnet.public_a.id
tags = { Name = "${var.resource_prefix}_natgw" }
}


# Private route table uses NAT
resource "aws_route_table" "private" {
vpc_id = aws_vpc.main.id
route { cidr_block = "0.0.0.0/0" nat_gateway_id = aws_nat_gateway.nat.id }
tags = { Name = "${var.resource_prefix}_private_rt" }
}
resource "aws_route_table_association" "priv_a" { subnet_id = aws_subnet.private_a.id; route_table_id = aws_route_table.private.id }
resource "aws_route_table_association" "priv_b" { subnet_id = aws_subnet.private_b.id; route_table_id = aws_route_table.private.id }


# Data source for AZs
data "aws_availability_zones" "available" {}


output "vpc_id" { value = aws_vpc.main.id }