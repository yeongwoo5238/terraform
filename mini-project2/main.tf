# 리전
provider "aws" {
    region = "ap-northeast-2"
}

module "network" {
    source = "./modules/network"
}

module "sg" {
    source = "./modules/sg"

    vpc_id = module.network.vpc_id
}

module "db" {
  source = "./modules/db"

  private_subnet_ids = module.network.private_subnet_ids
  db_sg_id           = module.sg.db_sg_id
}

module "web" {
  source = "./modules/web"

  vpc_id            = module.network.vpc_id
  public_subnet_ids = module.network.public_subnet_ids
  alb_sg_id         = module.sg.alb_sg_id
  web_sg_id         = module.sg.web_sg_id
  db_endpoint       = module.db.db_endpoint
}