# SG

resource "aws_security_group" "alb_sg" {
  name        = "alb_sg"
  description = "alb_sg inbound traffic and all outbound traffic"
  vpc_id      = var.vpc_id

  tags = var.albsg_tag
}

resource "aws_vpc_security_group_ingress_rule" "alb_in_22" {
  security_group_id = aws_security_group.alb_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 22
  ip_protocol       = "tcp"
  to_port           = 22
}

resource "aws_vpc_security_group_ingress_rule" "alb_in_80" {
  security_group_id = aws_security_group.alb_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  ip_protocol       = "tcp"
  to_port           = 80
}

resource "aws_vpc_security_group_egress_rule" "alb_out_all" {
  security_group_id = aws_security_group.alb_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1" # semantically equivalent to all ports
}

# web_sg
resource "aws_security_group" "web_sg" {
  name        = "web_sg"
  description = "web_sg inbound traffic and all outbound traffic"
  vpc_id      = var.vpc_id

  tags = var.websg_tag
}

resource "aws_vpc_security_group_ingress_rule" "web_in_22" {
  security_group_id = aws_security_group.web_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 22
  ip_protocol       = "tcp"
  to_port           = 22
}

resource "aws_vpc_security_group_ingress_rule" "web_in_80" {
  security_group_id            = aws_security_group.web_sg.id
  referenced_security_group_id = aws_security_group.alb_sg.id
  from_port                    = 80
  ip_protocol                  = "tcp"
  to_port                      = 80
}

resource "aws_vpc_security_group_egress_rule" "web_out_all" {
  security_group_id = aws_security_group.web_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1" # semantically equivalent to all ports
}

# db_sg
resource "aws_security_group" "db_sg" {
  name        = "db_sg"
  description = "db_sg inbound traffic and all outbound traffic"
  vpc_id      = var.vpc_id

  tags = var.dbsg_tag
}

resource "aws_vpc_security_group_ingress_rule" "db_in_3306" {
  security_group_id            = aws_security_group.db_sg.id
  referenced_security_group_id = aws_security_group.web_sg.id
  from_port                    = 3306
  ip_protocol                  = "tcp"
  to_port                      = 3306
}

resource "aws_vpc_security_group_egress_rule" "db_out_all" {
  security_group_id = aws_security_group.db_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1" # semantically equivalent to all ports
}