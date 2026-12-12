output "address" {
  description = "DB hostname"
  value       = aws_db_instance.this.address
}

output "port" {
  description = "DB port"
  value       = aws_db_instance.this.port
}

output "db_name" {
  description = "Database name"
  value       = aws_db_instance.this.db_name
}

output "identifier" {
  description = "DB instance identifier"
  value       = aws_db_instance.this.identifier
}

output "master_user_secret_arn" {
  description = "ARN of the RDS-managed secret with the master username and password"
  value       = aws_db_instance.this.master_user_secret[0].secret_arn
}
