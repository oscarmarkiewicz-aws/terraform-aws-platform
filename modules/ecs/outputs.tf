output "cluster_name" {
  description = "ECS cluster name"
  value       = aws_ecs_cluster.this.name
}

output "service_name" {
  description = "ECS service name"
  value       = aws_ecs_service.this.name
}

output "security_group_id" {
  description = "Task security group, the only source allowed by the RDS security group"
  value       = aws_security_group.service.id
}

output "log_group_name" {
  description = "CloudWatch log group of the containers"
  value       = aws_cloudwatch_log_group.this.name
}
