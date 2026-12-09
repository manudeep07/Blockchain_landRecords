
variable "region" {
  description = "AWS region"
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Project name"
  type        = string
  default     = "landrecords"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.small"
}

variable "root_volume_size_gb" {
  description = "EC2 root volume size"
  type        = number
  default     = 30
}

variable "key_pair_name" {
  description = "Name of an existing EC2 key pair in this AWS region"
  type        = string
}
