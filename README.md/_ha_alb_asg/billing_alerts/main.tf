provider "aws" { region = var.region }
variable "resource_prefix" {}
variable "public_subnets" { type = list(string) }
variable "private_subnets" { type = list(string) }
variable "asg_desired" { default = 2 }


# Security group for ALB
resource "aws_security_group" "alb_sg" {
name = "${var.resource_prefix}_alb_sg"
vpc_id = var.vpc_id
ingress = [{ from_port=80, to_port=80, protocol="tcp", cidr_blocks=["0.0.0.0/0"] }]
egress = [{ from_port=0, to_port=0, protocol="-1", cidr_blocks=["0.0.0.0/0"] }]
}


resource "aws_lb" "alb" {
name = "${var.resource_prefix}-alb"
internal = false
load_balancer_type = "application"
security_groups = [aws_security_group.alb_sg.id]
subnets = var.public_subnets
}


resource "aws_lb_target_group" "tg" {
name = "${var.resource_prefix}-tg"
port = 80
protocol = "HTTP"
vpc_id = var.vpc_id
health_check { path = "/" healthy_threshold = 2 unhealthy_threshold = 2 timeout = 5 interval = 30 }
}


resource "aws_lb_listener" "http" {
load_balancer_arn = aws_lb.alb.arn
port = "80"
protocol = "HTTP"
default_action { type = "forward" target_group_arn = aws_lb_target_group.tg.arn }
}


# Launch template
resource "aws_launch_template" "lt" {
name_prefix = "${var.resource_prefix}_lt"
image_id = data.aws_ami.ubuntu.id
instance_type = "t3.micro"
user_data = filebase64("../2_ec2_static_website/userdata.sh")
network_interfaces { associate_public_ip_address = false }
tag_specifications { resource_type = "instance" tags = { Name = "${var.resource_prefix}_asg_instance" } }
}


resource "aws_autoscaling_group" "asg" {
name = "${var.resource_prefix}_asg"
launch_template { id = aws_launch_template.lt.id }
vpc_zone_identifier = var.private_subnets
target_group_arns = [aws_lb_target_group.tg.arn]
desired_capacity = var.asg_desired
min_size = 1
max_size = 3
health_check_type = "EC2"
force_delete = true
tag { key = "Name" value = "${var.resource_prefix}_asg" propagate_at_launch = true }
}


data "aws_ami" "ubuntu" { most_recent = true; owners = ["099720109477"]; filter { name = "name" values = ["ubuntu/images/hvm-ssd/ubuntu-focal-20.04-amd64-server-*"] } }