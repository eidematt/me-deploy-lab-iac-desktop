# Quick Start - Your Specific Configuration

## Your Azure Details
- **Subscription ID**: f9d48530-b0e5-4c7a-bbad-211f7604f01b
- **Subscription Name**: AZ-104
- **Tenant ID**: f3feb555-d1d6-432d-b947-ad6c52d0005b

## Quick Deployment Steps

1. **Create your terraform.tfvars file:**
```bash
cd C:\Temp\me-deploy-lab-iac-desktop
copy terraform.tfvars.example terraform.tfvars
```

2. **Edit terraform.tfvars** - the subscription_id is already filled in with your current subscription. Just update:
   - `admin_password` - Set a strong password (12+ characters)
   - `allowed_rdp_source` - Change from "0.0.0.0/0" to your public IP for security

3. **Initialize and deploy:**
```bash
terraform init
terraform plan
terraform apply
```

## Example terraform.tfvars Content

```hcl
subscription_id = "f9d48530-b0e5-4c7a-bbad-211f7604f01b"
location        = "eastus"
admin_username  = "azureadmin"
admin_password  = "ChangeThisPassword123!"

# Get your IP from: https://ifconfig.me
allowed_rdp_source = "0.0.0.0/0"  # Change this!

tags = {
  Environment = "Lab"
  ManagedBy   = "Terraform"
  Purpose     = "Development"
}
```

## Troubleshooting

If you get authentication errors:
```bash
az login
az account set --subscription "f9d48530-b0e5-4c7a-bbad-211f7604f01b"
az account show
```

Then retry terraform commands.
