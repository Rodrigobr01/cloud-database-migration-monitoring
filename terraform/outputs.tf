output "rds_endpoint" {
  value = aws_db_instance.db.address
}
output "master_secret_arn" {
  value     = aws_db_instance.db.master_user_secret[0].secret_arn
  sensitive = true
}
output "db_security_group_id" {
  value = aws_security_group.db.id
}
