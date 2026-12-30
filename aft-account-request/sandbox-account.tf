module "sandbox_app_account" {
  source = "./modules/aft-account-request"

  control_tower_parameters = {
    AccountEmail              = "aws-sandbox-app01@company.com"
    AccountName               = "sandbox-app01"
    ManagedOrganizationalUnit = "Sandbox"
    SSOUserEmail              = "platform-admin@company.com"
    SSOUserFirstName          = "Platform"
    SSOUserLastName           = "Admin"
  }

  account_tags = {
    "Environment" = "Sandbox"
    "CostCenter"  = "CC-104-CloudOps"
    "Owner"       = "Platform-Team"
  }

  change_management_parameters = {
    change_requested_by = "Platform Engineering"
    change_reason       = "Standardized golden-path sandbox account"
  }

  account_customizations_name = "account-baseline"
}