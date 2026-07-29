 terraform {
   backend "s3" {
  bucket       = "naui-dive-stream-tfstate"
  key          = "naui-dive-stream/terraform.tfstate"
  region       = "us-east-2"
  use_lockfile = true
}
 }