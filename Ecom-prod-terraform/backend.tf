terraform {
  backend "s3" {
    bucket         = "ecom-prod-terraform-state-bucket"
    key            = "environments/ecom-prod/terraform.tfstate"
    region         = "ap-south-1"
    encrypt        = true
    use_lockfile   = true
  }
}