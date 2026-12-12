output "alb_dns_name" {
  description = "Public URL of the app (HTTP)"
  value       = "http://${module.alb.dns_name}"
}

output "ecr_repository_url" {
  description = "ECR repository for the app image"
  value       = module.ecr.repository_url
}

output "codebuild_project_name" {
  description = "CodeBuild project that builds the image"
  value       = module.codebuild.project_name
}

output "source_bucket" {
  description = "Bucket for the zipped app/ source"
  value       = module.codebuild.source_bucket
}

output "ecs_cluster_name" {
  description = "ECS cluster name"
  value       = module.ecs.cluster_name
}

output "ecs_service_name" {
  description = "ECS service name"
  value       = module.ecs.service_name
}

output "target_group_name" {
  description = "ALB target group name"
  value       = module.alb.target_group_name
}

output "db_identifier" {
  description = "RDS instance identifier"
  value       = module.rds.identifier
}
