output "security_group_id" {
  value = aws_security_group.web.id
}

output "bucket_name" {
  value = aws_s3_bucket.assets.id
}

output "role_name" {
  value = aws_iam_role.app.name
}
