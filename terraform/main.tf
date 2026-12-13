data "aws_vpc" "existing" {
  id = var.vpc_id
}
data "aws_security_group" "source" {
  id = var.source_security_group_id
}
resource "terraform_data" "guard" {
  lifecycle {
    precondition {
      condition     = var.allow_provisioning && data.aws_security_group.source.vpc_id == data.aws_vpc.existing.id
      error_message = "Explicitly approve cost and verify that the source SG belongs to the VPC."
    }
  }
}
resource "aws_subnet" "db" {
  for_each                = var.private_subnets
  vpc_id                  = data.aws_vpc.existing.id
  cidr_block              = each.value.cidr
  availability_zone       = each.value.az
  map_public_ip_on_launch = false
  depends_on              = [terraform_data.guard]
}
resource "aws_route_table" "isolated" {
  vpc_id     = data.aws_vpc.existing.id
  depends_on = [terraform_data.guard]
}
resource "aws_route_table_association" "db" {
  for_each       = aws_subnet.db
  subnet_id      = each.value.id
  route_table_id = aws_route_table.isolated.id
}
resource "aws_security_group" "db" {
  name_prefix = "portfolio-db-"
  description = "MariaDB access from source application only"
  vpc_id      = data.aws_vpc.existing.id
  depends_on  = [terraform_data.guard]
}
resource "aws_vpc_security_group_ingress_rule" "mysql" {
  security_group_id            = aws_security_group.db.id
  referenced_security_group_id = data.aws_security_group.source.id
  ip_protocol                  = "tcp"
  from_port                    = 3306
  to_port                      = 3306
}
resource "aws_db_subnet_group" "db" {
  name_prefix = "portfolio-db-"
  subnet_ids  = [for s in aws_subnet.db : s.id]
}
resource "aws_db_parameter_group" "tls" {
  name_prefix = "portfolio-mariadb-"
  family      = "mariadb10.11"
  depends_on  = [terraform_data.guard]
  parameter {
    name  = "require_secure_transport"
    value = "ON"
  }
}
resource "aws_db_instance" "db" {
  identifier                  = "portfolio-cafe-db"
  engine                      = "mariadb"
  engine_version              = var.engine_version
  instance_class              = var.instance_class
  allocated_storage           = 20
  storage_type                = "gp3"
  storage_encrypted           = true
  username                    = "dbadmin"
  manage_master_user_password = true
  publicly_accessible         = false
  multi_az                    = false
  backup_retention_period     = 7
  db_subnet_group_name        = aws_db_subnet_group.db.name
  parameter_group_name        = aws_db_parameter_group.tls.name
  vpc_security_group_ids      = [aws_security_group.db.id]
  deletion_protection         = true
  skip_final_snapshot         = false
  final_snapshot_identifier   = "portfolio-cafe-db-final"
  depends_on                  = [aws_route_table_association.db, aws_vpc_security_group_ingress_rule.mysql]
  lifecycle {
    precondition {
      condition     = startswith(var.engine_version, "10.11.")
      error_message = "Select an available MariaDB 10.11 patch version for the parameter group."
    }
  }
}
resource "aws_cloudwatch_metric_alarm" "cpu" {
  alarm_name          = "portfolio-cafe-db-cpu-high"
  namespace           = "AWS/RDS"
  metric_name         = "CPUUtilization"
  statistic           = "Average"
  period              = 300
  evaluation_periods  = 3
  threshold           = 80
  comparison_operator = "GreaterThanThreshold"
  treat_missing_data  = "missing"
  dimensions          = { DBInstanceIdentifier = aws_db_instance.db.identifier }
}
