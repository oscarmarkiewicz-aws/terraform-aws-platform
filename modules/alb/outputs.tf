output "dns_name" {
  description = "Public DNS name of the ALB"
  value       = aws_lb.this.dns_name
}

output "security_group_id" {
  description = "ALB security group, the only source allowed by the ECS security group"
  value       = aws_security_group.alb.id
}

output "target_group_arn" {
  description = "Target group the ECS service registers its tasks in"
  value       = aws_lb_target_group.this.arn
}

output "target_group_name" {
  description = "Target group name"
  value       = aws_lb_target_group.this.name
}

output "arn_suffix" {
  description = "ALB ARN suffix"
  value       = aws_lb.this.arn_suffix
}
