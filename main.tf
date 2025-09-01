prasanth@prasanth:~/terraform-demo$ cat main.tf
provider "aws" {
  region = "us-east-2"
}

# Security Group for Web Server
resource "aws_security_group" "web_sg" {
  name        = "terraform-web-sg"
  description = "Allow HTTP and SSH inbound traffic"

  ingress {
    description = "Allow HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Allow SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "Terraform Web SG"
  }
}

# EC2 Instance with Apache Web Server
resource "aws_instance" "example" {
  ami           = "ami-0cfde0ea8edd312d4" # Ubuntu 22.04 in us-east-2
  instance_type = "t3.micro"
  vpc_security_group_ids = [aws_security_group.web_sg.id]

  user_data = <<-EOF
              #!/bin/bash
              apt update -y
              apt install -y apache2
              systemctl enable apache2
              systemctl start apache2
              echo "<h5>Hello from Prasanth This is a Terraform Web Server!</h5>" > /var/www/html/index.html
              EOF

  tags = {
    Name = "Terraform Web Server"
  }
}

# Output the Public IP and URL
output "web_server_ip" {
  value = aws_instance.example.public_ip
}

output "web_server_url" {
  value = "http://${aws_instance.example.public_ip}"
}
