output "region" {
  value = var.region
}

output "app_url" {
  description = "Open this in your browser"
  value       = "http://${aws_lb.public.dns_name}"
}

output "public_alb_dns" {
  value = aws_lb.public.dns_name
}

output "internal_alb_dns" {
  value = aws_lb.internal.dns_name
}

output "rds_endpoint" {
  value = aws_db_instance.main.address
}

output "web_asg_name" {
  value = aws_autoscaling_group.web.name
}

output "app_asg_name" {
  value = aws_autoscaling_group.app.name
}

output "vpc_id" {
  value = aws_vpc.main.id
}

output "db_password_parameter" {
  value = aws_ssm_parameter.db_password.name
}
