output "repository_name" {
  description = "Repository name"
  value       = aws_ecr_repository.this.name
}

output "repository_url" {
  description = "Repository URL used in docker push and in the task definition"
  value       = aws_ecr_repository.this.repository_url
}

output "repository_arn" {
  description = "Repository ARN, used to scope IAM permissions"
  value       = aws_ecr_repository.this.arn
}
