# install-node.ps1
# Installs Node.js LTS using winget or choco, then verifies install

function Check-Command($cmd) {
    return (Get-Command $cmd -ErrorAction SilentlyContinue) -ne $null
}

if (Check-Command "winget") {
    Write-Host "Using winget to install Node.js LTS..."
    winget install -e --id OpenJS.NodeJS.LTS -h
} elseif (Check-Command "choco") {
    Write-Host "Using Chocolatey to install Node.js LTS..."
    choco install nodejs-lts -y
} else {
    Write-Warning "Neither winget nor choco found. Please install Node.js manually from https://nodejs.org/"
    exit 1
}

# Refresh environment for new PATH (may require new terminal)
Write-Host "Verifying Node.js installation..."
node -v
npm -v
