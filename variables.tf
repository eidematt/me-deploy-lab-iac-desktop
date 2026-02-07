variable "subscription_id" {
  description = "Azure subscription ID"
  type        = string
  default     = null # Will use Azure CLI default subscription if not specified
}

variable "location" {
  description = "Azure region for resources"
  type        = string
  default     = "eastus"
}

variable "admin_username" {
  description = "Administrator username for the VM"
  type        = string
  default     = "azureadmin"
}

variable "admin_password" {
  description = "Administrator password for the VM"
  type        = string
  sensitive   = true
  
  validation {
    condition     = length(var.admin_password) >= 12
    error_message = "Password must be at least 12 characters long."
  }
}

variable "allowed_rdp_source" {
  description = "Source IP address or CIDR range allowed to RDP to the VM. Use your public IP or '0.0.0.0/0' for testing (not recommended for production)"
  type        = string
  default     = "0.0.0.0/0" # Change this to your IP for security
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default = {
    Environment = "Lab"
    ManagedBy   = "Terraform"
    Purpose     = "Development"
  }
}
