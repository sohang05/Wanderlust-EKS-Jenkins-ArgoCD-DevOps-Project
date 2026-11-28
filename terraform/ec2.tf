# --------------------------------------------------
# 1. Default VPC
# --------------------------------------------------

resource "aws_default_vpc" "default" {
  tags = {
    Name = "Jenkins-Default-VPC"
  }
}

# --------------------------------------------------
# 2. AWS Key Pair
# --------------------------------------------------

resource "aws_key_pair" "jenkins_key" {
  key_name   = var.key_name
  public_key = file(var.public_key_path)

  tags = {
    Name = "Jenkins-Terraform-Key"
  }
}


# --------------------------------------------------
# 3. Security Group
# --------------------------------------------------

resource "aws_security_group" "jenkins_sg" {
  name        = "jenkins-master-worker-sg"
  description = "Security group for Jenkins Master and Worker"
  vpc_id      = aws_default_vpc.default.id

  # SSH access from your IP
  ingress {
    description = "SSH access"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.admin_cidr]
  }

  # Jenkins dashboard access
  ingress {
    description = "Jenkins Web UI"
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = [var.admin_cidr]
  }

  # Jenkins inbound agent communication
  ingress {
    description     = "Jenkins Worker Agent"
    from_port       = 50000
    to_port         = 50000
    protocol        = "tcp"
    self            = true
  }

  # Allow outbound traffic
  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "Jenkins-Master-Worker-SG"
  }
}


# --------------------------------------------------
# 4. Jenkins Master EC2
# --------------------------------------------------

resource "aws_instance" "jenkins_master" {
  ami                         = var.ami_id
  instance_type               = var.master_instance_type
  key_name                    = aws_key_pair.jenkins_key.key_name
  vpc_security_group_ids      = [aws_security_group.jenkins_sg.id]
  associate_public_ip_address = true

  root_block_device {
    volume_size           = var.master_volume_size
    volume_type           = "gp3"
    encrypted             = true
    delete_on_termination = true
  }

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  tags = {
    Name        = "Jenkins-Master"
    Role        = "Jenkins-Master"
    Environment = "Personal-Lab"
  }
}


# --------------------------------------------------
# 5. Jenkins Worker EC2
# --------------------------------------------------

resource "aws_instance" "jenkins_worker" {
  ami                         = var.ami_id
  instance_type               = var.worker_instance_type
  key_name                    = aws_key_pair.jenkins_key.key_name
  vpc_security_group_ids      = [aws_security_group.jenkins_sg.id]
  associate_public_ip_address = true

  root_block_device {
    volume_size           = var.worker_volume_size
    volume_type           = "gp3"
    encrypted             = true
    delete_on_termination = true
  }

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  tags = {
    Name        = "Jenkins-Worker"
    Role        = "Jenkins-Worker"
    Environment = "Personal-Lab"
  }
}


# --------------------------------------------------
# 6. Outputs
# --------------------------------------------------

output "jenkins_master_public_ip" {
  description = "Public IP of Jenkins Master"
  value       = aws_instance.jenkins_master.public_ip
}

output "jenkins_master_url" {
  description = "Jenkins Dashboard URL"
  value       = "http://${aws_instance.jenkins_master.public_ip}:8080"
}

output "jenkins_worker_public_ip" {
  description = "Public IP of Jenkins Worker"
  value       = aws_instance.jenkins_worker.public_ip
}

output "jenkins_worker_private_ip" {
  description = "Private IP of Jenkins Worker"
  value       = aws_instance.jenkins_worker.private_ip
}

