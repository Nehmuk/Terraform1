terraform {
  backend "s3" {
    bucket       = "neha-tfstate-ap-ne2-01"
    key          = "terraform.tfstate"
    region       = "ap-northeast-2"
    encrypt      = true
    use_lockfile = true
  }
}
