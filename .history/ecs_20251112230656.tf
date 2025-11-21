# ========== ECR ==========
resource "aws_ecr_repository" "sports_api" {
name = var.app_name
image_scanning_configuration { scan_on_push = true }
tags = { Name = var.app_name }
}


# ========== ECS Cluster ==========
resource "aws_ecs_cluster" "sports_api_cluster" {
name = "${var.app_name}-cluster"
}


# ========== Task Definition ==========
resource "aws_ecs_task_definition" "sports_api_task" {
family = var.app_name
network_mode = "awsvpc"
requires_compatibilities = ["FARGATE"]
cpu = "256"
memory = "512"
execution_role_arn = aws_iam_role.ecs_task_execution.arn


container_definitions = jsonencode([
{
name = var.app_name
image = "${aws_ecr_repository.sports_api.repository_url}:latest"
cpu = 256
memory = 512
essential = true
portMappings = [{ containerPort = 8080, hostPort = 8080, protocol = "tcp" }]
environment = [ { name = "SPORTS_API_KEY", value = var.sports_api_key } ]
logConfiguration = {
logDriver = "awslogs"
options = {
awslogs-group = "/ecs/${var.app_name}"
awslogs-region = var.aws_region
awslogs-stream-prefix = "ecs"
}
}
}
])
}


resource "aws_cloudwatch_log_group" "ecs_logs" {
name = "/ecs/${var.app_name}"
retention_in_days = 14
}


# ========== ECS Service ==========
resource "aws_ecs_service" "sports_api_service" {
name = "${var.app_name}-service"
cluster = aws_ecs_cluster.sports_api_cluster.id
task_definition = aws_ecs_task_definition.sports_api_task.arn
desired_count = var.desired_count
launch_type = "FARGATE"


network_configuration {
subnets = [for s in aws_subnet.public : s.id]
security_groups = [aws_security_group.ecs_sg.id]
assign_public_ip = true
}


load_balancer {
target_group_arn = aws_lb_target_group.sports_api_tg.arn
container_name = var.app_name
container_port = 8080
}


depends_on = [aws_lb_listener.http]
}