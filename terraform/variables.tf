variable "aws_region" {
  description = "AWS region where resources will be provisioned"
  default     = "us-east-2"
}

variable "ami_id" {
  description = "AMI ID for the EC2 instance"
  default     = "ami-00c110ece1fb90c0f"
  
}
variable "master_instance_type" {
  description = "EC2 instance type for Jenkins Master"
  type        = string
  default     = "m7i-flex.large"
}

variable "worker_instance_type" {
  description = "EC2 instance type for Jenkins Worker"
  type        = string
  default     = "m7i-flex.large"
}

variable "key_name" {
  description = "AWS EC2 key pair name"
  type        = string
  default     = "jenkins-terraform-key"
}

variable "public_key_path" {
  description = "Local path to your SSH public key"
  type        = string
  default     = "C:/Users/sohan/Documents/wanderlust-devops-project/Wanderlust-Mega-Project/terraform/terra-key.pub"
}

variable "admin_cidr" {
  description = "Your public IP address in CIDR notation, for example 203.0.113.10/32"
  type        = string
}

variable "master_volume_size" {
  description = "Root EBS volume size for Jenkins Master"
  type        = number
  default     = 20
}

variable "worker_volume_size" {
  description = "Root EBS volume size for Jenkins Worker"
  type        = number
  default     = 20
}
