terraform {
  backend "s3" {
    key    = "demo/terraform.tfstate"
    region = "us-east-2"
  }
}
