output "alb_dns_name" {
description = "ALB DNS name"
value = aws_lb.sports_api_alb.dns_name
}


output "api_gateway_url" {
description = "API Gateway invoke URL for /sports"
value = "${aws_api_gateway_deployment.sports_api_deployment.invoke_url}sports"
}


output "ecr_repo_url" {
value = aws_ecr_repository.sports_api.repository_url
}