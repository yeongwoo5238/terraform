# 1) VPC
resource "aws_vpc" "myVPC" {
  cidr_block       = "10.0.0.0/16"
  enable_dns_hostnames = true

  tags = var.myvpc_tag
}

# 2) IGW
resource "aws_internet_gateway" "myIGW" {
  vpc_id = aws_vpc.myVPC.id

  tags = var.myigw_tag
}

# 3) Subnet
# Public Subnet A
resource "aws_subnet" "pub_a" {
  vpc_id                  = aws_vpc.myVPC.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "ap-northeast-2a"
  map_public_ip_on_launch = true

  tags = var.mypub_a_tag
}

# Public Subnet B
resource "aws_subnet" "pub_b" {
  vpc_id                  = aws_vpc.myVPC.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "ap-northeast-2c"
  map_public_ip_on_launch = true

  tags = var.mypub_b_tag
}

# Private Subnet A
resource "aws_subnet" "pri_a" {
  vpc_id            = aws_vpc.myVPC.id
  cidr_block        = "10.0.11.0/24"
  availability_zone = "ap-northeast-2a"

  tags = var.mypri_a_tag
}

# Private Subnet b
resource "aws_subnet" "pri_b" {
  vpc_id            = aws_vpc.myVPC.id
  cidr_block        = "10.0.21.0/24"
  availability_zone = "ap-northeast-2c"

  tags = var.mypri_b_tag
}

# 4) PubRT
resource "aws_route_table" "myPubRT" {
  vpc_id = aws_vpc.myVPC.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.myIGW.id
  }

  tags = var.mypubrt_tag
}

# 4) PriRT
resource "aws_route_table" "myPriRT" {
  vpc_id = aws_vpc.myVPC.id

  tags = var.myprirt_tag
}

resource "aws_route_table_association" "pub_a_assoc" {
  subnet_id      = aws_subnet.pub_a.id
  route_table_id = aws_route_table.myPubRT.id
}

resource "aws_route_table_association" "pub_b_assoc" {
  subnet_id      = aws_subnet.pub_b.id
  route_table_id = aws_route_table.myPubRT.id
}

resource "aws_route_table_association" "pri_a_assoc" {
  subnet_id      = aws_subnet.pri_a.id
  route_table_id = aws_route_table.myPriRT.id
}
resource "aws_route_table_association" "pri_b_assoc" {
  subnet_id      = aws_subnet.pri_b.id
  route_table_id = aws_route_table.myPriRT.id
}