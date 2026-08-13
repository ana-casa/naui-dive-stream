resource "aws_s3_bucket" "dive_data" {
  bucket = "naui-dive-stream-data"
#   force_destroy = true
}
