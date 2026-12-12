output "project_name" {
  description = "CodeBuild project name, used in aws codebuild start-build"
  value       = aws_codebuild_project.this.name
}

output "source_bucket" {
  description = "Bucket for the zipped source"
  value       = aws_s3_bucket.source.bucket
}

output "source_key" {
  description = "Object key of the zipped source"
  value       = var.source_key
}

output "log_group_name" {
  description = "CloudWatch log group of the builds"
  value       = aws_cloudwatch_log_group.this.name
}
