variable "region" {
  type    = string
  default = "us-west-2"
}
variable "vpc_id" {
  type = string
}
variable "source_security_group_id" {
  type = string
}
variable "private_subnets" {
  description = "Two unused CIDRs in the existing VPC, different AZs."
  type        = map(object({ cidr = string, az = string }))
  validation {
    condition     = length(var.private_subnets) == 2 && length(distinct([for s in var.private_subnets : s.az])) == 2
    error_message = "Provide exactly two private subnets in different AZs."
  }
}
variable "engine_version" {
  type        = string
  description = "Confirm availability with describe-orderable-db-instance-options."
}
variable "instance_class" {
  type    = string
  default = "db.t3.micro"
}
variable "allow_provisioning" {
  type    = bool
  default = false
}
