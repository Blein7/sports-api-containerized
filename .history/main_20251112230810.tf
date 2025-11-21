resource "aws_vpc" "main" {
cidr_block = var.vpc_cidr
tags = { Name = "${var.app_name}-vpc" }
}


resource "aws_internet_gateway" "igw" {
vpc_id = aws_vpc.main.id
tags = { Name = "${var.app_name}-igw" }
}


resource "aws_subnet" "public" {
for_each = toset(var.public_subnet_cidrs)
vpc_id = aws_vpc.main.id
cidr_block = each.value
map_public_ip_on_launch = true
tags = { Name = "${var.app_name}-public-${replace(each.value, ".", "-")}" }
}


resource "aws_route_table" "public" {
vpc_id = aws_vpc.main.id
tags = { Name = "${var.app_name}-public-rt" }
}


resource "aws_route" "default_route" {
route_table_id = aws_route_table.public.id
destination_cidr_block = "0.0.0.0/0"
gateway_id = aws_internet_gateway.igw.id
}


resource "aws_route_table_association" "public_assoc" {
for_each = aws_subnet.public
subnet_id = each.value.id
route_table_id = aws_route_table.public.id
}


# ========== Security Groups ==========
resource "aws_security_group" "alb_sg" {
name = "${var.app_name}-alb-sg"
vpc_id = aws_vpc.main.id


ingress {
from_port = 80
to_port = 80
protocol = "tcp"
cidr_blocks = ["0.0.0.0/0"]
}


egress {
from_port = 0
to_port = 0
protocol = "-1"
cidr_blocks = ["0.0.0.0/0"]
}
}


resource "aws_security_group" "ecs_sg" {
name = "${var.app_name}-ecs-sg"
vpc_id = aws_vpc.main.id



# Allow ALB to talk to ECS tasks on 8080
ingress {
from_port = 8080
to_port = 8080
protocol = "tcp"
security_groups = [aws_security_group.alb_sg.id]
}


# allow outbound
egress {
from_port = 0
to_port = 0
}
}