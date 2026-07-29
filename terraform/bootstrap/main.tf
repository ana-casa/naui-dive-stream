provider "aws" {
  region = "us-east-2"
}

data "aws_s3_bucket" "tfstate" {
  bucket = "naui-dive-stream-tfstate"
}
