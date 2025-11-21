variable "aws_region" {
description = "AWS region to deploy into"
type = string
default = "us-east-1"
}


variable "app_name" {
description = "Application name prefix"
type = string
default = "sports-api"
}


variable "sports_api_key" {
description = "API key for external sports provider"
type = string
sensitive = true
}


variable "vpc_cidr" {
type = string
default = "10.0.0.0/16"
}


variable "public_subnet_cidrs" {
type = list(string)
default = ["10.0.1.0/24", "10.0.2.0/24"]
}


variable "desired_count" {
type = number
default = 2
}

variable "sports_api_key" {
  description = "Sports API key for querying real-time data"
  type        = string
}

variable "aws_region" {
  description = "AWS region for deployment"
  type        = string
  default     = "us-east-1"
}