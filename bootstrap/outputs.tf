output "state_bucket_name" {
  description = "Bucket name to use in the S3 backend of every layer"
  value       = aws_s3_bucket.state.bucket
}