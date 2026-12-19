variable "aws_region" {
  description = "AWS region to provision the EC2 web server"
  type        = string
  default     = "us-east-1"
}

variable "instance_type" {
  description = "EC2 instance type (Free Tier eligible)"
  type        = string
  default     = "t2.micro"
}

variable "student_name" {
  description = "Your name or student ID for resource tagging"
  type        = string
  default     = "ccd-student"
}
