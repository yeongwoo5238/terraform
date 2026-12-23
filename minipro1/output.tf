output "EC2_public_ip" {
    value = aws_instance.myDevEC2.public_ip

}

output "EC2_web_url" {
    value = "http://${aws_instance.myDevEC2.public_ip}"
}

output "EC2_ssh_url" {
    value = "ssh -i ~/.ssh/id_ed25519 ec2-user@${aws_instance.myDevEC2.public_ip}"
}