
# Create Security Group
resource "aws_security_group" "web_sg" {
  name        = "Terraform-Website-SG"
  description = "Allow SSH and HTTP"

  # Allow SSH from anywhere (Classroom Demo)
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow HTTP from anywhere
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow all outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Create EC2 Instance
resource "aws_instance" "web_server" {
  ami           = var.ami_id
  instance_type = var.instance_type

  associate_public_ip_address = true

  vpc_security_group_ids = [
    aws_security_group.web_sg.id
  ]

  # Install Nginx and deploy website from GitHub
  user_data = <<-EOF
    #!/bin/bash
    apt-get update -y
    apt-get install -y nginx git

    git clone --depth 1 ${var.github_repo} /tmp/website-repo

    cp /tmp/website-repo/website/index.html /var/www/html/index.html

    systemctl enable nginx
    systemctl restart nginx
  EOF

  tags = {
    Name = "Terraform-Website-Server"
  }
}
