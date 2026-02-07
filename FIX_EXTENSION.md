# Fixing the Custom Script Extension Error

The VM deployed successfully, but the Custom Script Extension failed because the script wasn't properly embedded. I've fixed the configuration to run the installation commands inline.

## Quick Fix - Option 1: Remove and Recreate Extension Only

The VM is fine - we just need to recreate the extension:

```powershell
# Remove the failed extension from state
terraform state rm azurerm_virtual_machine_extension.setup

# Apply to create the extension with the new configuration
terraform apply
```

This will only recreate the extension and leave your VM intact.

## Option 2: Full Redeploy (if Option 1 doesn't work)

```powershell
# Destroy everything
terraform destroy

# Re-apply with the fixed configuration
terraform apply
```

## What Was Fixed

**Before:** Extension tried to execute a file (`setup.ps1`) that didn't exist on the VM

**After:** Extension runs PowerShell commands directly inline:
- Install PowerShell 7
- Install Azure CLI  
- Install Git
- Install VS Code
- Download and install Terraform to C:\terraform

All commands run inline without file dependencies, which is more reliable for Custom Script Extensions.

## Verify Installation After Fix

Once the extension succeeds, RDP to the VM and verify:

```powershell
pwsh --version
az --version
git --version
code --version
terraform version
```

All commands should work (you may need to open a new PowerShell window for PATH changes to take effect).
