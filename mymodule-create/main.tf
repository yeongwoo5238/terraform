provider "aws" {
  region = var.region
}

module "net" {
  source = "./modules/net"

  vpc_cidr   = var.vpc_cidr
  pubsn_cidr = var.pubsn_cidr
}

module "ec2" {
  source = "./modules/ec2"

  vpc_id        = module.net.vpc_id
  subnet_id     = module.net.subnet_id
  instance_type = var.instance_type
  key_name      = var.key_name
}