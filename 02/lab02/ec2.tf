# Provider 설정
provider "aws" {
  region = "us-east-2"
}

# EC2 인스턴스 AMI ID를 위한 Data Source 조회
# * Amazon Linux 2023 AMI
data "aws_ami" "amazonLinux" {
  most_recent = true

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-kernel-6.*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  owners = ["137112412989"]
}

# 1) Security Group 추가 (22/tcp)
resource "aws_security_group" "allow_ssh" {
  name        = "allow_ssh"
  description = "Allow 22/tcp inbound traffic and all outbound traffic"

  tags = {
    Name = "allow_ssh"
  }
}

resource "aws_vpc_security_group_ingress_rule" "allow_22" {
  security_group_id = aws_security_group.allow_ssh.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 22
  to_port           = 22
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "allow_all" {
  security_group_id = aws_security_group.allow_ssh.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

# 2) Key Pair 추가 (mykeypair)
resource "aws_key_pair" "mykeypair" {
  key_name   = "mykeypair"
  public_key = file("~/.ssh/id_rsa.pub")
}

# EC2 생성 (Security Group & Key Pair 연결)
resource "aws_instance" "myInstance" {
  ami                    = data.aws_ami.amazonLinux.id
  instance_type          = "t2.micro"
  vpc_security_group_ids = [aws_security_group.allow_ssh.id]
  key_name               = aws_key_pair.mykeypair.key_name

  tags = {
    Name = "myInstance"
  }
}

output "ami_id" {
  value       = aws_instance.myInstance.ami
  description = "Amazon Linux 2023 AMI ID"
}

output "public_ip" {
  value       = aws_instance.myInstance.public_ip
  description = "EC2 Public IP"
}