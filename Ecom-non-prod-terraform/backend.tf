terraform {
  backend "s3" {
    bucket       = "ecom-nonprod-terraform-state-bucket"
    key          = "environments/ecom-dev/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }
}

