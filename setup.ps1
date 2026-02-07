# Setup Script for Windows 11 Lab VM
# This script installs required applications using winget and downloads Terraform

# Set error handling
$ErrorActionPreference = "Continue"

# Function to write log messages
function Write-Log {
    param([string]$Message)
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    Write-Output "$timestamp - $Message"
    Add-Content -Path "C:\setup-log.txt" -Value "$timestamp - $Message"
}

Write-Log "Starting VM setup process..."

# Ensure winget is available (should be on Windows 11)
try {
    $wingetPath = Get-Command winget -ErrorAction Stop
    Write-Log "Winget found at: $($wingetPath.Source)"
} catch {
    Write-Log "ERROR: Winget not found. Installing App Installer..."
    # On Windows 11, winget should be pre-installed, but just in case
    Add-AppxPackage -RegisterByFamilyName -MainPackage Microsoft.DesktopAppInstaller_8wekyb3d8bbwe
    Start-Sleep -Seconds 10
}

# Accept winget source agreements
Write-Log "Accepting winget agreements..."
winget list --accept-source-agreements | Out-Null

# Install PowerShell 7
Write-Log "Installing PowerShell 7..."
try {
    winget install --id Microsoft.PowerShell --source winget --silent --accept-package-agreements --accept-source-agreements
    Write-Log "PowerShell 7 installation completed"
} catch {
    Write-Log "ERROR installing PowerShell 7: $_"
}

# Install Azure CLI
Write-Log "Installing Azure CLI..."
try {
    winget install --exact --id Microsoft.AzureCLI --silent --accept-package-agreements --accept-source-agreements
    Write-Log "Azure CLI installation completed"
} catch {
    Write-Log "ERROR installing Azure CLI: $_"
}

# Install Git
Write-Log "Installing Git..."
try {
    winget install --id Git.Git -e --source winget --silent --accept-package-agreements --accept-source-agreements
    Write-Log "Git installation completed"
} catch {
    Write-Log "ERROR installing Git: $_"
}

# Install VS Code
Write-Log "Installing Visual Studio Code..."
try {
    winget install -e --id Microsoft.VisualStudioCode --silent --accept-package-agreements --accept-source-agreements
    Write-Log "VS Code installation completed"
} catch {
    Write-Log "ERROR installing VS Code: $_"
}

# Download and install Terraform
Write-Log "Downloading and installing Terraform..."
try {
    # Create terraform directory
    $terraformDir = "C:\terraform"
    if (-not (Test-Path $terraformDir)) {
        New-Item -ItemType Directory -Path $terraformDir -Force | Out-Null
        Write-Log "Created directory: $terraformDir"
    }

    # Get latest Terraform version
    $terraformVersion = "1.10.3" # Update this to latest stable version as needed
    $terraformUrl = "https://releases.hashicorp.com/terraform/${terraformVersion}/terraform_${terraformVersion}_windows_amd64.zip"
    $terraformZip = "$env:TEMP\terraform.zip"

    Write-Log "Downloading Terraform version $terraformVersion..."
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    Invoke-WebRequest -Uri $terraformUrl -OutFile $terraformZip -UseBasicParsing

    # Extract Terraform
    Write-Log "Extracting Terraform to $terraformDir..."
    Expand-Archive -Path $terraformZip -DestinationPath $terraformDir -Force
    Remove-Item $terraformZip -Force

    Write-Log "Terraform extracted successfully"

    # Add to system PATH if not already present
    $currentPath = [Environment]::GetEnvironmentVariable("Path", "Machine")
    if ($currentPath -notlike "*$terraformDir*") {
        Write-Log "Adding $terraformDir to system PATH..."
        [Environment]::SetEnvironmentVariable(
            "Path",
            "$currentPath;$terraformDir",
            "Machine"
        )
        Write-Log "System PATH updated"
    } else {
        Write-Log "Terraform directory already in system PATH"
    }

    # Verify Terraform installation
    $env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
    $terraformExe = Get-Command terraform.exe -ErrorAction SilentlyContinue
    if ($terraformExe) {
        Write-Log "Terraform successfully installed at: $($terraformExe.Source)"
        $terraformVersionOutput = & terraform version
        Write-Log "Terraform version: $terraformVersionOutput"
    } else {
        Write-Log "WARNING: Terraform installed but not found in PATH. May need to restart PowerShell."
    }

} catch {
    Write-Log "ERROR installing Terraform: $_"
}

# Final status
Write-Log "Setup process completed!"
Write-Log "Log file location: C:\setup-log.txt"
Write-Log "Note: You may need to restart PowerShell or log off/on for PATH changes to take effect."

# Create a desktop shortcut to the log file for easy access
$WshShell = New-Object -comObject WScript.Shell
$Shortcut = $WshShell.CreateShortcut("$env:PUBLIC\Desktop\Setup-Log.lnk")
$Shortcut.TargetPath = "C:\setup-log.txt"
$Shortcut.Save()

Write-Log "Desktop shortcut created for setup log"
