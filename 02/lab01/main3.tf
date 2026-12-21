############################
# Public Subnet에 NAT Gateway 추가
# Private Subnet 생성
# Private Subnet을 위한 Routing table 생성 및 연결
# * default route(NAT Gateway)
# Security Group
# EC2 생성
# * Amazon Linux 2023 AMI
# * private subnet 지정
# * user_data
# * keypair
# * security group
#############################
# 1. Public Subnet에 NAT Gateway 추가
# * EIP 추가하고 NAT Gateway 추가/EIP 할당
resource "aws_eip" "myEIP" {
  domain = "vpc"

  tags = {
    Name = "myEIP"
  }
}

resource "aws_nat_gateway" "myNAT-GW" {
  allocation_id = aws_eip.myEIP.id
  subnet_id     = aws_subnet.myPubSN.id

  tags = {
    Name = "myNAT-GW"
  }

  # To ensure proper ordering, it is recommended to add an explicit dependency
  # on the Internet Gateway for the VPC.
  depends_on = [aws_internet_gateway.myIGW]
}
# 2. Private Subnet 생성
resource "aws_subnet" "myPriSN" {
  vpc_id     = aws_vpc.myVPC.id
  cidr_block = "10.0.2.0/24"

  tags = {
    Name = "myPriSN"
  }
}

# 3. Private Subnet을 위한 Routing table 생성 및 연결
# * default route(NAT Gateway)

resource "aws_route_table" "myPriRT" {
  vpc_id = aws_vpc.myVPC.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_nat_gateway.myNAT-GW.id
  }

  tags = {
    Name = "myPriRT"
  }
}

resource "aws_route_table_association" "myPriRTassoc" {
  subnet_id      = aws_subnet.myPriSN.id
  route_table_id = aws_route_table.myPriRT.id
}
# 4. Security Group
# 4. Security Group
resource "aws_security_group" "myPriSG" {
  name        = "myPriSG"
  description = "Allow 22,80/tcp inbound traffic and all outbound traffic"
  vpc_id      = aws_vpc.myVPC.id

  tags = {
    Name = "myPriSG"
  }
}

resource "aws_vpc_security_group_ingress_rule" "myPriSG_22" {
  security_group_id = aws_security_group.myPriSG.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 22
  to_port           = 22
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "myPriSG_80" {
  security_group_id = aws_security_group.myPriSG.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "myPriSG_all" {
  security_group_id = aws_security_group.myPriSG.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

# 5. EC2 생성
# * Amazon Linux 2023 AMI
# * private subnet 지정
# * user_data
# * keypair
# * security group
resource "aws_instance" "myPriEC2" {
  ami                    = data.aws_ami.myAMI.id
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.myPriSN.id
  vpc_security_group_ids = [aws_security_group.myPriSG.id]
  key_name               = "mykeypair2"

  user_data = <<-EOF
    #!/bin/bash
    dnf install -y httpd
    echo "MY PRI WEB" > /var/www/html/index.html
    systemctl enable --now httpd
  EOF

  tags = {
    Name = "myPriEC2"
  }
}