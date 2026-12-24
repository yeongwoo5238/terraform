output "vpc_id" {
  value = module.net.vpc_id
}

output "subnet_id" {
  value = module.net.subnet_id
}

output "ec2_public_ip" {
  value = module.ec2.public_ip
}

output "ec2_ssh" {
  value = "ssh -i ~/.ssh/id_rsa ec2-user@${module.ec2.public_ip}"
}