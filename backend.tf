terraform {
  backend "s3" {
    bucket         = "terraform-state-lesson-5-mykhailov-viacheslav-20260621"
    key            = "lesson-5/terraform.tfstate"
    region         = "us-west-2"
    dynamodb_table = "terraform-locks"
    encrypt        = true
  }
}