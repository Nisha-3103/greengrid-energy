
# ==================================================
# GreenGrid Energy - AWS Infrastructure
# ==================================================

# Ubuntu 24.04 LTS AMI
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "root-device-type"
    values = ["ebs"]
  }
}

# ==================================================
# 1. VPC
# ==================================================

resource "aws_vpc" "greengrid_vpc" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "${var.project_name}-vpc"
  }
}

# ==================================================
# 2. Public Subnet
# ==================================================

resource "aws_subnet" "greengrid_public_subnet" {
  vpc_id                  = aws_vpc.greengrid_vpc.id
  cidr_block              = var.public_subnet_cidr
  availability_zone       = "ap-south-1a"
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.project_name}-public-subnet"
  }
}

# ==================================================
# 3. Internet Gateway
# ==================================================

resource "aws_internet_gateway" "greengrid_igw" {
  vpc_id = aws_vpc.greengrid_vpc.id

  tags = {
    Name = "${var.project_name}-igw"
  }
}

# ==================================================
# 4. Public Route Table
# ==================================================

resource "aws_route_table" "greengrid_route_table" {
  vpc_id = aws_vpc.greengrid_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.greengrid_igw.id
  }

  tags = {
    Name = "${var.project_name}-public-route-table"
  }
}

resource "aws_route_table_association" "greengrid_route_association" {
  subnet_id      = aws_subnet.greengrid_public_subnet.id
  route_table_id = aws_route_table.greengrid_route_table.id
}

# ==================================================
# 5. Security Group
# ==================================================

resource "aws_security_group" "greengrid_sg" {
  name        = "${var.project_name}-security-group"
  description = "Security group for GreenGrid Energy application"
  vpc_id      = aws_vpc.greengrid_vpc.id

  # SSH access restricted to your public IP
  ingress {
    description = "SSH access"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.ssh_allowed_cidr]
  }

  # Flask application
  ingress {
    description = "GreenGrid application"
    from_port   = 5000
    to_port     = 5000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Allow outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-security-group"
  }
}

# ==================================================
# 6. EC2 Instance
# ==================================================

resource "aws_instance" "greengrid_server" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.greengrid_public_subnet.id
  vpc_security_group_ids      = [aws_security_group.greengrid_sg.id]
  associate_public_ip_address = true

  # Existing AWS key pair
  key_name = var.key_pair_name

  # Require IMDSv2
  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  # Encrypted root storage
  root_block_device {
    volume_size           = 8
    volume_type           = "gp2"
    encrypted             = true
    delete_on_termination = true
  }

  tags = {
    Name = "${var.project_name}-server"
  }
}

