#!/bin/bash

# Deploy script for LegalAI .NET Core 8
# Direct deployment without Docker

set -e

echo "=========================================="
echo "Installing .NET Core 8 Runtime"
echo "=========================================="

# Install .NET Core 8 Runtime
if ! command -v dotnet &> /dev/null; then
    echo "Installing .NET Core 8..."
    wget https://packages.microsoft.com/config/ubuntu/$(lsb_release -rs)/packages-microsoft-prod.deb -O packages-microsoft-prod.deb
    sudo dpkg -i packages-microsoft-prod.deb
    rm packages-microsoft-prod.deb
    sudo apt-get update
    sudo apt-get install -y aspnetcore-runtime-8.0
else
    echo ".NET already installed"
fi

# Verify installation
echo ""
echo "Checking .NET installation..."
dotnet --list-runtimes

echo ""
echo "=========================================="
echo "Setting up application"
echo "=========================================="

# Create directories
sudo mkdir -p /var/www/legalai/keys
sudo chown -R www-data:www-data /var/www/legalai
sudo chmod -R 755 /var/www/legalai

# Setup systemd service
echo ""
echo "Creating systemd service..."
sudo tee /etc/systemd/system/legalai.service > /dev/null <<EOF
[Unit]
Description=LegalAI .NET Core 8 Application
After=network.target

[Service]
Type=notify
WorkingDirectory=/var/www/legalai
ExecStart=/usr/bin/dotnet /var/www/legalai/LegalAI_Offical.dll
Restart=always
RestartSec=10
KillSignal=SIGINT
SyslogIdentifier=legalai
User=www-data
Environment=ASPNETCORE_ENVIRONMENT=Production
Environment=DOTNET_PRINT_TELEMETRY_MESSAGE=false
Environment=ASPNETCORE_URLS=http://localhost:5000

[Install]
WantedBy=multi-user.target
EOF

# Reload systemd
sudo systemctl daemon-reload

# Enable and start service
sudo systemctl enable legalai
sudo systemctl restart legalai

echo ""
echo "Waiting for application to start..."
sleep 5

# Check status
echo ""
echo "=========================================="
echo "Application Status"
echo "=========================================="
sudo systemctl status legalai --no-pager | head -10

echo ""
echo "=========================================="
echo "Deployment completed!"
echo ""
echo "Next step: Run ./setup-nginx.sh"
echo "=========================================="
