# db
resource "aws_db_subnet_group" "my_db_sng" {
  name       = "my-db-subnet-group"
  subnet_ids = var.private_subnet_ids

  tags = {
    Name = "My DB subnet group"
  }
}

resource "aws_db_instance" "default" {
  allocated_storage    = 20
  db_name              = "mydb"
  engine               = "mysql"
  engine_version       = "8.0"
  instance_class       = "db.t3.micro"
  username             = "foo"
  password             = "foobarbaz"
  skip_final_snapshot  = true  
  db_subnet_group_name   = aws_db_subnet_group.my_db_sng.name
  vpc_security_group_ids = [var.db_sg_id]
  
}
