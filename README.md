# Windows 11 Lab VM - Azure Terraform Deployment

This Terraform configuration deploys a Windows 11 VM in Azure using Azure Verified Modules (AVM) with automatic application installation.

## What Gets Deployed

### Infrastructure
- **Resource Group**: New resource group for all resources
- **Virtual Network**: 10.0.0.0/16 with a default subnet (10.0.1.0/24)
- **Public IP**: Static Standard SKU public IP
- **Network Interface**: Connected to the subnet with the public IP
- **Network Security Group**: Allows RDP (TCP 3389) from specified source
- **Windows 11 VM**: 
  - **Size**: Standard_D4s_v5 (4 vCPU, 16 GB RAM)
  - **OS**: Windows 11 23H2 Pro
  - **OS Disk**: 128 GB Standard SSD

### Installed Applications
The following applications are automatically installed via Custom Script Extension:
- **PowerShell 7** (latest)
- **Azure CLI** (latest)
- **Git** (latest)
- **Visual Studio Code** (latest)
- **Terraform** (downloaded to C:\terraform and added to system PATH)

## Prerequisites

1. **Azure Subscription**: Active Azure subscription
2. **Terraform**: Version 1.6.0 or later
3. **Azure CLI**: For authentication (optional but recommended)
4. **Permissions**: Contributor or Owner role on the subscription/resource group

## Deployment Steps

### 1. Authenticate to Azure

```bash
# Login to Azure
az login

# Set your subscription (if you have multiple)
az account set --subscription "Your-Subscription-Name-or-ID"

# Verify your subscription
az account show
```

### 2. Prepare Configuration

```bash
# Clone or download the configuration files to a directory
cd /path/to/terraform/config

# Create your terraform.tfvars file from the example
cp terraform.tfvars.example terraform.tfvars

# Edit terraform.tfvars with your values
# IMPORTANT: Set a strong admin_password and your allowed_rdp_source IP
```

### 3. Deploy Infrastructure

```bash
# Initialize Terraform
terraform init

# Review the deployment plan
terraform plan

# Apply the configuration
terraform apply

# When prompted, type 'yes' to confirm
```

The deployment typically takes 10-15 minutes, including the application installation.

### 4. Access Your VM

After deployment, Terraform will output the connection information:

```bash
# Get outputs
terraform output

# Connect via RDP
terraform output rdp_connection_string
```

You can also connect manually:
1. Copy the public IP from the output
2. Open Remote Desktop Connection (mstsc)
3. Enter the IP address
4. Use the credentials from your terraform.tfvars

### 5. Verify Application Installation

1. Log into the VM via RDP
2. Check the setup log: `C:\setup-log.txt` (shortcut on desktop)
3. Verify installations:
   ```powershell
   # Open PowerShell and run:
   pwsh --version          # PowerShell 7
   az --version            # Azure CLI
   git --version           # Git
   code --version          # VS Code
   terraform version       # Terraform
   ```

## Post-Deployment

### Update System PATH
If Terraform is not recognized immediately:
1. Close and reopen PowerShell/Command Prompt, OR
2. Log off and log back in, OR
3. Restart the VM

### Configure Git (Optional)
```powershell
git config --global user.name "Your Name"
git config --global user.email "your.email@example.com"
```

### Install Additional VS Code Extensions (Optional)
```powershell
code --install-extension hashicorp.terraform
code --install-extension ms-vscode.powershell
code --install-extension ms-azuretools.vscode-azureterraform
```

## Security Considerations

⚠️ **IMPORTANT SECURITY NOTES**:

1. **RDP Access**: By default, RDP is allowed from `0.0.0.0/0` (anywhere). Update `allowed_rdp_source` in terraform.tfvars to your specific IP address:
   ```hcl
   allowed_rdp_source = "203.0.113.45/32"  # Your public IP
   ```

2. **Strong Password**: Ensure your admin_password meets complexity requirements:
   - At least 12 characters
   - Mix of uppercase, lowercase, numbers, and symbols

3. **Auto-Shutdown**: Consider enabling auto-shutdown in main.tf to save costs

4. **Just-In-Time Access**: For production, use Azure Bastion or JIT access instead of public RDP

## Cost Management

This VM will incur costs while running. To minimize costs:

```bash
# Stop the VM when not in use
az vm deallocate --resource-group <rg-name> --name <vm-name>

# Start the VM when needed
az vm start --resource-group <rg-name> --name <vm-name>

# Or destroy everything when done
terraform destroy
```

Estimated costs (East US):
- Standard_D4s_v5: ~$0.192/hour (~$140/month if running 24/7)
- Standard SSD 128 GB: ~$10/month
- Public IP: ~$3.65/month
- Networking: Minimal

**Total**: ~$150-160/month if running continuously

## Customization

### Change VM Size
Edit `main.tf` and modify the `sku_size`:
```hcl
sku_size = "Standard_D2s_v5"  # 2 vCPU, 8 GB RAM (cheaper)
```

### Add Data Disks
Add to the VM module in `main.tf`:
```hcl
data_disks = {
  disk1 = {
    caching              = "ReadWrite"
    storage_account_type = "StandardSSD_LRS"
    disk_size_gb         = 256
    lun                  = 0
  }
}
```

### Install Additional Software
Edit `setup.ps1` and add more winget install commands or download steps.

### Enable Auto-Shutdown
Uncomment the `auto_shutdown_config` block in main.tf.

## Troubleshooting

### Application Installation Fails
1. Check the setup log on the VM: `C:\setup-log.txt`
2. Re-run the script manually in PowerShell as Administrator
3. Check internet connectivity from the VM

### Cannot RDP to VM
1. Verify NSG rules allow your IP
2. Check if VM is running: `az vm get-instance-view`
3. Verify public IP is assigned correctly

### Terraform Errors
```bash
# Clear Terraform state and retry
rm -rf .terraform
terraform init
terraform plan
```

## Clean Up

To remove all deployed resources:

```bash
# Destroy all resources
terraform destroy

# Type 'yes' when prompted
```

This will delete:
- The VM and all disks
- Network resources (VNet, subnet, NIC, NSG, Public IP)
- The resource group

## File Structure

```
.
├── main.tf                    # Main Terraform configuration
├── variables.tf               # Variable definitions
├── outputs.tf                 # Output values
├── setup.ps1                  # PowerShell setup script
├── terraform.tfvars.example   # Example variables file
└── README.md                  # This file
```

## Azure Verified Modules Used

- **Virtual Network**: `Azure/avm-res-network-virtualnetwork/azurerm`
- **Virtual Machine**: `Azure/avm-res-compute-virtualmachine/azurerm`

These modules follow Microsoft best practices and are maintained by the Azure team.

## Support

For issues or questions:
1. Check the setup log on the VM
2. Review Azure activity logs in the portal
3. Examine Terraform state: `terraform show`
4. Check AVM module documentation:
   - [AVM Virtual Machine](https://registry.terraform.io/modules/Azure/avm-res-compute-virtualmachine/azurerm/latest)
   - [AVM Virtual Network](https://registry.terraform.io/modules/Azure/avm-res-network-virtualnetwork/azurerm/latest)

## License

This configuration is provided as-is for educational and lab purposes.
