variable "account_id" {}
variable "region" {}
variable "client_name" {}
variable "environment" {}

provider "aws" {
  region = var.region
}

# ---- VPC ----

module "vpc" {
  source = "../../../modules/vpc"
  # source = "git::https://github.com/kevin/infra-repo.git//modules/vpc?ref=module-vpc-v1.0.0"
  # Provided this was the url of the v1.1.0 versioned module, would look something likes this

  name                 = "client-a-staging"
  cidr_block           = "10.0.0.0/16"
  azs                  = ["us-east-1a", "us-east-1b"]
  public_subnet_cidrs  = ["10.0.1.0/24", "10.0.2.0/24"]
  private_subnet_cidrs = ["10.0.3.0/24", "10.0.4.0/24"]

  tags = {
    client = "client-a"
    env    = "staging"
  }
}


# ---- EKS ----

module "eks" {
  source = "../../../modules/eks"

  name            = "client-a-staging"
  cluster_version = "1.27"
  subnet_ids      = module.vpc.private_subnet_ids
  instance_types  = ["t3.medium"]
  kms_key_arn = module.kms.key_arn

  desired_size = 2
  min_size     = 1
  max_size     = 4
}

# ---- RDS ----

resource "aws_db_subnet_group" "main" {
  name       = "client-a-staging-db-subnet-group"
  subnet_ids = module.vpc.private_subnet_ids

  tags = {
    Name = "client-a-staging-db-subnet-group"
  }
}

resource "aws_security_group" "rds" {
  name        = "client-a-staging-rds-sg"
  description = "Allow postgres from EKS nodes"
  vpc_id      = module.vpc.vpc_id

  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["10.0.3.0/24", "10.0.4.0/24"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_db_instance" "main" {
  identifier        = "client-a-staging-postgres"
  engine            = "postgres"
  engine_version    = "14.7"
  instance_class    = "db.t3.micro"
  allocated_storage = 20
  storage_type      = "gp2"

  db_name  = "appdb"
  username = "postgres"
  password = "CHANGEME_supersecret123" # TODO: move to secrets manager

  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [aws_security_group.rds.id]

  skip_final_snapshot = true
  multi_az            = false

  tags = {
    Name   = "client-a-staging"
    client = "client-a"
    env    = "staging"
  }
}


# --- KMS ---
module "kms" {
  source = "../../../modules/kms"

  client_name = var.client_name
  environment = var.environment
}