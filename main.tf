resource "aws_s3_bucket" "demo" {
  bucket_prefix = "${var.bucket_prefix}${terraform.workspace}-"

  tags = {
    Environment = terraform.workspace
  }
}
