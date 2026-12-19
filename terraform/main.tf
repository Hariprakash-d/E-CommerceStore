

# Fetch the latest Ubuntu 22.04 LTS AMI in ap-south-1
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# 1. VPC and Networking Setup
resource "aws_vpc" "ecommerce_vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "ecommerce-vpc"
  }
}

resource "aws_subnet" "public_subnet" {
  vpc_id                  = aws_vpc.ecommerce_vpc.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true
  availability_zone       = "ap-south-1a"

  tags = {
    Name = "ecommerce-public-subnet"
  }
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.ecommerce_vpc.id

  tags = {
    Name = "ecommerce-igw"
  }
}

resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.ecommerce_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    Name = "ecommerce-public-rt"
  }
}

resource "aws_route_table_association" "public_rta" {
  subnet_id      = aws_subnet.public_subnet.id
  route_table_id = aws_route_table.public_rt.id
}

# 2. Security Group Configuration
resource "aws_security_group" "ecommerce_sg" {
  name        = "ecommerce-microservices-sg"
  description = "Allow HTTP to frontend, SSH, and internal microservice ports"
  vpc_id      = aws_vpc.ecommerce_vpc.id

  # Inbound HTTP (Port 80 & 3000) to Frontend
  ingress {
    description = "HTTP Port 80"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Frontend Port 3000"
    from_port   = 3000
    to_port     = 3000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Optional: SSH access for debugging
  ingress {
    description = "SSH Access"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Internal Communication between services (3001-3004 & MongoDB 27017)
  ingress {
    description = "Internal Microservices Communication"
    from_port   = 3001
    to_port     = 3004
    protocol    = "tcp"
    self        = true
  }

  ingress {
    description = "Internal MongoDB Communication"
    from_port   = 27017
    to_port     = 27017
    protocol    = "tcp"
    self        = true
  }

  # Microservices Communication (3001-3004)
  ingress {
    description = "Microservices Communication"
    from_port   = 3001
    to_port     = 3004
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow all outbound traffic (to pull Docker images)
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  

  tags = {
    Name = "ecommerce-sg"
  }
}

# 3. EC2 Instance & Docker Deployment via User Data
resource "aws_instance" "ecommerce_server" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = "t3.small" # Changed from t2.medium for Free Tier
  subnet_id              = aws_subnet.public_subnet.id
  vpc_security_group_ids = [aws_security_group.ecommerce_sg.id]

  user_data = <<-EOF
              #!/bin/bash
              # Add 2GB swap so 5 Node containers don't run out of memory on t2.micro
              fallocate -l 2G /swapfile
              chmod 600 /swapfile
              mkswap /swapfile
              swapon /swapfile

              apt-get update -y
              apt-get install -y docker.io
              systemctl start docker
              systemctl enable docker

              docker network create ecommerce-net

              docker run -d --name user-service --network ecommerce-net -p 3001:3001 hariprakashd/ecom-user:latest
              docker run -d --name product-service --network ecommerce-net -p 3002:3002 hariprakashd/ecom-products:latest
              docker run -d --name order-service --network ecommerce-net -p 3003:3003 hariprakashd/ecom-orders:latest
              docker run -d --name cart-service --network ecommerce-net -p 3004:3004 hariprakashd/ecom-cart:latest
              docker run -d --name frontend --network ecommerce-net -p 80:3000 -p 3000:3000 hariprakashd/ecom-frontend:latest
              EOF

  tags = { Name = "E-Commerce-Docker-Host" }
}

