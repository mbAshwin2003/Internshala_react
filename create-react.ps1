<#
create-react.ps1
PowerShell helper to scaffold a Vite + React project on Windows.

Usage examples:
PS> D:\Internshala\create-react.ps1 -ProjectName my-app
PS> D:\Internshala\create-react.ps1 -ProjectName my-ts-app -Template react-ts -PackageManager pnpm -OpenVSCode -StartDev

Parameters:
 -ProjectName   : folder name for the new project (default: my-react-app)
 -Template      : "react" or "react-ts" (default: react)
 -PackageManager: npm | yarn | pnpm (default: npm)
 -Destination   : parent folder where the project will be created (default: D:\Internshala)
 -OpenVSCode    : open the project in VS Code after install
 -StartDev      : start the dev server in a new PowerShell window
#>

param(
    [string]$ProjectName = "my-react-app",
    [ValidateSet("react","react-ts")] [string]$Template = "react",
    [ValidateSet("npm","yarn","pnpm")] [string]$PackageManager = "npm",
    [string]$Destination = "D:\\Internshala",
    [switch]$OpenVSCode,
    [switch]$StartDev
)

function Check-Command($cmd) {
    if (-not (Get-Command $cmd -ErrorAction SilentlyContinue)) {
        Write-Warning "Command '$cmd' not found in PATH. You may need to install it or use a different PackageManager."
        return $false
    }
    return $true
}

# Basic checks
if (-not (Test-Path $Destination)) {
    Write-Host "Destination $Destination does not exist. Creating..."
    New-Item -ItemType Directory -Path $Destination -Force | Out-Null
}

Set-Location -Path $Destination

# Validate package manager presence
switch ($PackageManager) {
    'npm'  { if (-not (Check-Command 'npm')) { Write-Error 'npm not found. Install Node.js from https://nodejs.org/'; exit 1 } }
    'yarn' { if (-not (Check-Command 'yarn')) { Write-Error 'yarn not found. Install Yarn (https://yarnpkg.com/)'; exit 1 } }
    'pnpm' { if (-not (Check-Command 'pnpm')) { Write-Error 'pnpm not found. Install pnpm (https://pnpm.io/)'; exit 1 } }
}

Write-Host "Scaffolding project '$ProjectName' (template: $Template) using $PackageManager in $Destination"

# Run the create command
try {
    switch ($PackageManager) {
        'npm' {
            & npm create vite@latest $ProjectName -- --template $Template
        }
        'yarn' {
            & yarn create vite $ProjectName --template $Template
        }
        'pnpm' {
            & pnpm create vite $ProjectName -- --template $Template
        }
    }
} catch {
    Write-Error "Failed to scaffold project: $_"
    exit 1
}

$projectPath = Join-Path $Destination $ProjectName
if (-not (Test-Path $projectPath)) {
    Write-Error "Project folder was not created at $projectPath"
    exit 1
}

Set-Location -Path $projectPath

# Install dependencies
try {
    switch ($PackageManager) {
        'npm'  { & npm install }
        'yarn' { & yarn }
        'pnpm' { & pnpm install }
    }
} catch {
    Write-Error "Failed to install dependencies: $_"
    exit 1
}

# Optionally open VS Code
if ($OpenVSCode) {
    if (Get-Command code -ErrorAction SilentlyContinue) {
        Write-Host "Opening VS Code..."
        Start-Process -FilePath code -ArgumentList '.' -WorkingDirectory $projectPath -NoNewWindow
    } else {
        Write-Warning "'code' command not found. Make sure VS Code is installed and 'code' is on PATH to use -OpenVSCode."
    }
}

# Optionally start dev server in a new PowerShell window
if ($StartDev) {
    $devCmd = switch ($PackageManager) {
        'npm'  { 'npm run dev' }
        'yarn' { 'yarn dev' }
        'pnpm' { 'pnpm dev' }
    }
    Write-Host "Starting dev server in a new PowerShell window: $devCmd"
    Start-Process -FilePath 'powershell' -ArgumentList '-NoExit','-Command',$devCmd -WorkingDirectory $projectPath
}

Write-Host "Done. Project created at: $projectPath"
