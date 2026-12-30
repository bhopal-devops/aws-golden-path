provider "aws" {
  region = "ap-south-1"

  default_tags {
    tags = {
      Environment = "sandbox"
      CostCenter  = "CC-104-CloudOps"
      ManagedBy   = "Terraform-GoldenPath"
    }
  }
}

module "sandbox_baseline" {
  source             = "../../modules/account-baseline"
  account_name       = "sandbox-demo"
  cost_center        = "CC-104-CloudOps"
  monthly_budget_usd = "10"
  alert_email        = "bhopaldevai08@gmail.com"

}