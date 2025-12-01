#!/bin/bash

# Deploy Script cho LegalAI .NET Core 8
# Domain: legalintegrityanalytics.com
# Không sử dụng Docker

set -e

echo "=========================================="
echo "Deploy LegalAI .NET Core 8 Application"
echo "Domain: legalintegrityanalytics.com"
echo "=========================================="

# Kiểm tra quyền root
if [ "$EUID" -ne 0 ]; then 
    echo "Please run with sudo: sudo ./deploy.sh"
    exit 1
fi

# Step 1: Install .NET Core 8 Runtime
echo ""
echo "Step 1: Installing .NET Core 8 Runtime..."
if ! command -v dotnet &> /dev/null; then
    wget https://packages.microsoft.com/config/ubuntu/$(lsb_release -rs)/packages-microsoft-prod.deb -O packages-microsoft-prod.deb
    dpkg -i packages-microsoft-prod.deb
    rm packages-microsoft-prod.deb
    apt-get update
    apt-get install -y aspnetcore-runtime-8.0
else
    echo ".NET already installed"
fi

# Verify .NET version
dotnet --version

# Step 2: Install Nginx
echo ""
echo "Step 2: Installing Nginx..."
if ! command -v nginx &> /dev/null; then
    apt-get install -y nginx
else
    echo "Nginx already installed"
fi

# Step 3: Configure Nginx
echo ""
echo "Step 3: Configuring Nginx..."
cp nginx-site.conf /etc/nginx/sites-available/legalai
ln -sf /etc/nginx/sites-available/legalai /etc/nginx/sites-enabled/
rm -f /etc/nginx/sites-enabled/default

# Test Nginx config
nginx -t

# Step 4: Setup application directory
echo ""
echo "Step 4: Setting up application directory..."
mkdir -p /var/www/legalai/keys
chown -R www-data:www-data /var/www/legalai
chmod -R 755 /var/www/legalai

# Step 5: Setup systemd service
echo ""
echo "Step 5: Setting up systemd service..."
cp legalai.service /etc/systemd/system/
systemctl daemon-reload

# Step 6: Configure firewall
echo ""
echo "Step 6: Configuring firewall..."
ufw allow 22/tcp
ufw allow 80/tcp
ufw allow 443/tcp
ufw --force enable

# Step 7: Start services
echo ""
echo "Step 7: Starting services..."
systemctl restart nginx
systemctl enable nginx

systemctl restart legalai
systemctl enable legalai

# Wait for startup
echo ""
echo "Waiting for application to start..."
sleep 5

# Step 8: Check status
echo ""
echo "=========================================="
echo "Deployment Status"
echo "=========================================="
echo ""
echo "Nginx Status:"
systemctl status nginx --no-pager | head -3
echo ""
echo "LegalAI Application Status:"
systemctl status legalai --no-pager | head -5
echo ""
echo "Listening Ports:"
netstat -tlnp | grep -E ':80|:5000'
echo ""
echo "=========================================="
echo "Deployment Completed!"
echo ""
echo "Access your application at:"
echo "  https://legalintegrityanalytics.com"
echo ""
echo "Useful commands:"
echo "  View logs: sudo journalctl -u legalai -f"
echo "  Restart app: sudo systemctl restart legalai"
echo "  Stop app: sudo systemctl stop legalai"
echo "  Restart nginx: sudo systemctl restart nginx"
echo "=========================================="
