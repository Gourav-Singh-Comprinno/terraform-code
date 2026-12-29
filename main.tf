terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  # State lives in the shared state bucket. The drift detector reads it from here.
  backend "s3" {
    bucket       = "tf-state-739275465833-day08"
    key          = "drift-test/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }
}

provider "aws" {
  region              = var.region
  profile             = var.aws_profile # unset in CI (OIDC); set with -var or TF_VAR_aws_profile locally
  allowed_account_ids = [var.account_id]

  default_tags {
    tags = {
      Project   = "drift-test"
      ManagedBy = "terraform"
    }
  }
}

data "aws_vpc" "default" {
  default = true
}

# Security group: a good drift target (someone opens a port in the console).
resource "aws_security_group" "web" {
  name        = "drift-test-web"
  description = "Drift test web security group"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    description = "HTTPS from internal network"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/8"]
  }

  ingress {
    description = "drift-test"
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/8"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name  = "drift-test-web"
    Owner = "digvijay"
  }
}

# S3 bucket: drift target for tags, versioning and public access settings.
resource "aws_s3_bucket" "assets" {
  bucket = "drift-test-assets-${var.account_id}"

  tags = {
    Name = "drift-test-assets"
  }
}

resource "aws_s3_bucket_versioning" "assets" {
  bucket = aws_s3_bucket.assets.id

  versioning_configuration {
    status = "Suspended"
  }
}

resource "aws_s3_bucket_public_access_block" "assets" {
  bucket = aws_s3_bucket.assets.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# IAM role with a managed policy attachment: drift target for policy changes.
resource "aws_iam_role" "app" {
  name        = "drift-test-app"
  description = "changed in console for drift test"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = "sts:AssumeRole"
      Principal = { Service = "ec2.amazonaws.com" }
    }]
  })

  tags = {
    Name = "drift-test-app"
  }
}

resource "aws_iam_role_policy_attachment" "app_readonly_s3" {
  role       = aws_iam_role.app.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess"
}
