provider "aws" {
  region = "us-east-1"
  access_key = ""
  secret_key = ""
}

# 1. Create vpc

resource "aws_vpc" "prod-vpc" {
  cidr_block = "10.0.0.0/16"
  tags = {
    Name = "production"
  }
}

# 2. Create internet gateway

resource "aws_internet_gateway" "gw" {
  vpc_id = aws_vpc.prod-vpc.id

  
}

# 3. Create Custom Route Table

resource "aws_route_table" "prod-route-table" {
  vpc_id = aws_vpc.prod-vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.gw.id
  }


  tags = {
    Name = "prod"
  }
}

# 4. Create a Subnet
resource "aws_subnet" "prod-subnet1" {
  vpc_id            = aws_vpc.prod-vpc.id
  cidr_block        = "10.0.0.0/24" 
  availability_zone = "us-east-1a"

  tags = {
    Name = "prod-subnet"
  }

}

# 5. Associate Route Table with Subnet
resource "aws_route_table_association" "prod-subnet-association" {
  subnet_id      = aws_subnet.prod-subnet1.id
  route_table_id = aws_route_table.prod-route-table.id
}

# 6. Create Security Group
resource "aws_security_group" "prod-sg" {
  name        = "prod-sg"
  description = "Security group for production environment"
  vpc_id      = aws_vpc.prod-vpc.id

  ingress {
    description = " Allow HTTP traffic"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
}

ingress {
    description = " Allow HTTP traffic"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
}

ingress {
    description = " Allow SSH traffic"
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
    Name = "allow all"
      }

}      

# 7. Create a network interface
resource "aws_network_interface" "prod-nic" {
  subnet_id       = aws_subnet.prod-subnet1.id
  private_ip = "10.0.1.50"
  security_groups = [aws_security_group.prod-sg.id]

}

# 8. Assign an elastic IP to the network interface

resource "aws_eip" "prod-eip" {
  instance = aws_instance.web-sever.id
  depends_on = [aws_internet_gateway.gw]
}

output "server_public_ip" {
  value = aws_eip.prod-eip.public_ip
  
}

# 9. Create an Ubuntu instance / enable apache2

resource "aws_instance" "web-sever" {
  ami           = "ami-020cba7c55df1f615" # Ubuntu Server 24.04 LTS
  instance_type = "t3.micro"
  availability_zone = "us-east-1a"
  key_name      = "first-key" 
  # subnet_id and security_groups removed to avoid conflict with network_interface
  network_interface {
    network_interface_id = aws_network_interface.prod-nic.id
    device_index         = 0
  }

  user_data = <<-EOF
              #!/bin/bash -xe
              export DEBIAN_FRONTEND=noninteractive
              apt-get update
              apt-get install -y apache2
              systemctl start apache2
              systemctl enable apache2
              echo "<h1>Welcome to my web server!</h1>" > /var/www/html/index.html
              EOF

  tags = {
    Name = "web-server"    
  }
  
}