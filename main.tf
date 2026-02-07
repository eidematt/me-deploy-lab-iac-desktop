terraform {
  required_version = ">= 1.6.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

provider "azurerm" {
  features {
    resource_group {
      prevent_deletion_if_contains_resources = false
    }
  }
  
  use_cli         = true
  subscription_id = var.subscription_id
}

# Extract subnet ID for easier reference
locals {
  subnet_id = module.vnet.subnets["default"].resource_id
}

# Random string for unique naming
resource "random_string" "suffix" {
  length  = 6
  special = false
  upper   = false
}

# Resource Group
resource "azurerm_resource_group" "lab" {
  name     = "rg-lab-vm-${random_string.suffix.result}"
  location = var.location
  tags     = var.tags
}

# Virtual Network using AVM
module "vnet" {
  source  = "Azure/avm-res-network-virtualnetwork/azurerm"
  version = "~> 0.7"

  parent_id     = azurerm_resource_group.lab.id
  name          = "vnet-lab-${random_string.suffix.result}"
  location      = azurerm_resource_group.lab.location
  address_space = ["10.0.0.0/16"]

  subnets = {
    default = {
      name             = "snet-default"
      address_prefixes = ["10.0.1.0/24"]
    }
  }

  tags = var.tags
}

# Public IP
resource "azurerm_public_ip" "vm" {
  name                = "pip-lab-vm-${random_string.suffix.result}"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

# Network Security Group with RDP access
resource "azurerm_network_security_group" "vm" {
  name                = "nsg-lab-vm-${random_string.suffix.result}"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name

  security_rule {
    name                       = "AllowRDP"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "3389"
    source_address_prefix      = var.allowed_rdp_source
    destination_address_prefix = "*"
  }

  tags = var.tags
}

# Network Interface
resource "azurerm_network_interface" "vm" {
  name                = "nic-lab-vm-${random_string.suffix.result}"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = local.subnet_id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.vm.id
  }

  tags = var.tags
}

# Associate NSG with NIC
resource "azurerm_network_interface_security_group_association" "vm" {
  network_interface_id      = azurerm_network_interface.vm.id
  network_security_group_id = azurerm_network_security_group.vm.id
}

# Windows 11 VM using native Azure provider
resource "azurerm_windows_virtual_machine" "lab" {
  name                = "vm-lab-${random_string.suffix.result}"
  resource_group_name = azurerm_resource_group.lab.name
  location            = azurerm_resource_group.lab.location
  size                = "Standard_D4s_v6" # 4 vCPU, 16 GB RAM
  admin_username      = var.admin_username
  admin_password      = var.admin_password

  network_interface_ids = [
    azurerm_network_interface.vm.id,
  ]

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "StandardSSD_LRS"
    disk_size_gb         = 128
  }

  source_image_reference {
    publisher = "MicrosoftWindowsDesktop"
    offer     = "Windows-11"
    sku       = "win11-23h2-pro"
    version   = "latest"
  }

  tags = var.tags

  depends_on = [
    azurerm_network_interface_security_group_association.vm
  ]
}

# Custom Script Extension for post-deployment configuration
resource "azurerm_virtual_machine_extension" "setup" {
  name                 = "SetupApps"
  virtual_machine_id   = azurerm_windows_virtual_machine.lab.id
  publisher            = "Microsoft.Compute"
  type                 = "CustomScriptExtension"
  type_handler_version = "1.10"

  settings = jsonencode({
    commandToExecute = <<-EOT
      powershell -ExecutionPolicy Unrestricted -Command "
        # Install PowerShell 7
        winget install --id Microsoft.PowerShell --source winget --silent --accept-package-agreements --accept-source-agreements;
        # Install Azure CLI
        winget install --exact --id Microsoft.AzureCLI --silent --accept-package-agreements --accept-source-agreements;
        # Install Git
        winget install --id Git.Git -e --source winget --silent --accept-package-agreements --accept-source-agreements;
        # Install VS Code
        winget install -e --id Microsoft.VisualStudioCode --silent --accept-package-agreements --accept-source-agreements;
        # Download and install Terraform
        New-Item -ItemType Directory -Path C:\terraform -Force;
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12;
        Invoke-WebRequest -Uri 'https://releases.hashicorp.com/terraform/1.10.3/terraform_1.10.3_windows_amd64.zip' -OutFile C:\temp-tf.zip;
        Expand-Archive -Path C:\temp-tf.zip -DestinationPath C:\terraform -Force;
        Remove-Item C:\temp-tf.zip -Force;
        [Environment]::SetEnvironmentVariable('Path', [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';C:\terraform', 'Machine');
      "
    EOT
  })

  tags = var.tags

  depends_on = [azurerm_windows_virtual_machine.lab]
}
