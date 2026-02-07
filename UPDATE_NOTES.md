# Configuration Update Notes

## Changes Made

Due to configuration complexity with the Azure Verified Module (AVM) for virtual machines, I've switched to using the native `azurerm_windows_virtual_machine` resource instead.

### What Changed:
- **Before**: Used `Azure/avm-res-compute-virtualmachine/azurerm` module
- **After**: Using native `azurerm_windows_virtual_machine` resource

### What Stayed the Same:
- VNet still uses AVM module (`Azure/avm-res-network-virtualnetwork/azurerm`)
- All VM specifications remain identical (4 vCPU, Standard SSD, Windows 11, etc.)
- Custom Script Extension for app installation
- All network configuration (Public IP, NSG, NIC)

### Benefits of This Approach:
- More direct control over VM configuration
- Simpler network interface integration
- Easier to troubleshoot
- Same end result with less complexity

## Next Steps

Since you have already created some resources with the AVM module, you'll need to clean up and start fresh:

```powershell
# Destroy existing resources
terraform destroy

# Re-initialize (to clear module cache)
Remove-Item -Recurse -Force .terraform
terraform init

# Deploy with new configuration
terraform plan
terraform apply
```

Or if you prefer to keep existing networking resources and just recreate the VM, that's also an option after the VM module resources are removed from state.
