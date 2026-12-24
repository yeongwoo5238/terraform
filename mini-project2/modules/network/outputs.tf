output "vpc_id" {
    value = aws_vpc.myVPC.id
}

output "public_subnet_ids" {
    value = [aws_subnet.pub_a.id, aws_subnet.pub_b.id]
}

output "private_subnet_ids" {
    value = [aws_subnet.pri_a.id, aws_subnet.pri_b.id]
}