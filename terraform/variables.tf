variable "region" {
  description = "AWS region"
  type        = string
  default     = "ap-south-1"
}

variable "project" {
  description = "Name prefix for all resources"
  type        = string
  default     = "cloudclinic"
}

variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "public_subnet_cidrs" {
  description = "One per AZ (ALB + NAT)"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "app_subnet_cidrs" {
  description = "Private subnets for the web and app tier instances"
  type        = list(string)
  default     = ["10.0.11.0/24", "10.0.12.0/24"]
}

variable "db_subnet_cidrs" {
  description = "Private subnets for RDS"
  type        = list(string)
  default     = ["10.0.21.0/24", "10.0.22.0/24"]
}

variable "instance_type" {
  type    = string
  default = "t3.micro"
}

variable "asg_min" {
  type    = number
  default = 2
}

variable "asg_desired" {
  type    = number
  default = 2
}

variable "asg_max" {
  type    = number
  default = 4
}

variable "db_instance_class" {
  type    = string
  default = "db.t3.micro"
}

variable "db_multi_az" {
  description = "Set true for a Multi-AZ standby (costs more; may be blocked on the AWS Free Plan)"
  type        = bool
  default     = false
}

variable "db_name" {
  type    = string
  default = "clinic"
}

variable "db_username" {
  type    = string
  default = "clinicadmin"
}

variable "tomcat_version" {
  type    = string
  default = "9.0.98"
}

variable "alert_email" {
  description = "Email for CloudWatch alarm notifications (leave empty to skip). You must confirm the SNS subscription email."
  type        = string
  default     = ""
}

variable "create_cloudtrail" {
  description = "Create a CloudTrail trail. Leave false if you already created one in the console."
  type        = bool
  default     = false
}

variable "domain_name" {
  description = "Optional record name, e.g. clinic.example.com (needs hosted_zone_id)"
  type        = string
  default     = ""
}

variable "hosted_zone_id" {
  description = "Optional Route 53 hosted zone ID that contains domain_name"
  type        = string
  default     = ""
}
