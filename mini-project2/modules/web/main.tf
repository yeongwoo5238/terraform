# 1) Application Load Balancer (ALB) 생성 - Public 서브넷 2개에 배치
resource "aws_lb" "test" {
  name               = "test-lb-tf"
  internal           = false             # 외부 인터넷에서 접근 가능한 ALB
  load_balancer_type = "application"     # L7 Application Load Balancer
  security_groups    = [var.alb_sg_id]   # ALB용 보안 그룹 연결 (80 포트 허용)
  subnets            = var.public_subnet_ids

  tags = {
    Environment = "production"
  }
}

# 2) Target Group 생성 
resource "aws_lb_target_group" "test" {
  name     = "tf-example-lb-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = var.vpc_id
}

# 3) Listener 생성 - ALB 80 포트로 들어온 요청을 Target Group으로 전달
resource "aws_lb_listener" "front_end" {
  load_balancer_arn = aws_lb.test.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.test.arn
  }
}


# 4) 최신 Amazon Linux 2023 AMI 자동 조회 (서울 리전 ap-northeast-2)
data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["137112412989"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }
}

# 5) Launch Template 생성 - ASG가 EC2를 찍어낼 설계도
resource "aws_launch_template" "web_lt" {
  name_prefix            = "web-lt-"
  image_id               = data.aws_ami.al2023.id
  instance_type          = "t3.micro"
  vpc_security_group_ids = [var.web_sg_id] # WEB/WAS용 보안 그룹 연결

  # httpd + php 설치 스크립트 실행
    user_data = filebase64("${path.module}/user_data.sh")

  tag_specifications {
    resource_type = "instance"
    tags = {
      Name = "my-web-was"
    }
  }
}

# 6) Auto Scaling Group (ASG) 생성 - 가용영역 2개에 EC2 2대 유지 및 Target Group 연결
resource "aws_autoscaling_group" "web_asg" {
  name                      = "web-asg"
  min_size                  = 2
  max_size                  = 2
  desired_capacity          = 2
  health_check_type         = "ELB" # ALB 헬스체크 기준
  health_check_grace_period = 300
  force_delete              = true

  vpc_zone_identifier = var.public_subnet_ids            # 가용영역 2a, 2c 서브넷
  target_group_arns   = [aws_lb_target_group.test.arn]   # ALB Target Group에 자동 등록

  launch_template {
    id      = aws_launch_template.web_lt.id
    version = "$Latest"
  }
}