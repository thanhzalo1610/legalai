#!/bin/bash

# Quick Deploy Script cho LegalAI
# Domain: legalintegrityanalytics.com

set -e

echo "=========================================="
echo "Quick Deploy LegalAI"
echo "Domain: legalintegrityanalytics.com"
echo "=========================================="

# Kiểm tra quyền root
if [ "$EUID" -ne 0 ]; then 
    echo "Please run with sudo"
    exit 1
fi

# Update system
echo "Step 1: Updating system..."
apt update

# Install Nginx if not installed
if ! command -v nginx &> /dev/null; then
    echo "Step 2: Installing Nginx..."
    apt install -y nginx
else
    echo "Step 2: Nginx already installed"
fi

# Configure Nginx
echo "Step 3: Configuring Nginx..."
cp nginx.conf /etc/nginx/sites-available/legalai
ln -sf /etc/nginx/sites-available/legalai /etc/nginx/sites-enabled/
rm -f /etc/nginx/sites-enabled/default

# Test Nginx config
echo "Step 4: Testing Nginx configuration..."
nginx -t

# Restart Nginx
echo "Step 5: Restarting Nginx..."
systemctl restart nginx
systemctl enable nginx

# Configure firewall
echo "Step 6: Configuring firewall..."
ufw allow 22/tcp
ufw allow 80/tcp
ufw allow 443/tcp
ufw --force enable

# Docker operations
echo "Step 7: Stopping old containers..."
docker-compose down 2>/dev/null || true

echo "Step 8: Building Docker image..."
docker-compose build

echo "Step 9: Starting containers..."
docker-compose up -d

# Wait for startup
echo "Step 10: Waiting for application to start..."
sleep 10

# Check status
echo ""
echo "=========================================="
echo "Deployment Status"
echo "=========================================="
echo ""
echo "Nginx Status:"
systemctl status nginx --no-pager | head -3
echo ""
echo "Docker Containers:"
docker-compose ps
echo ""
echo "Listening Ports:"
netstat -tlnp | grep -E ':80|:3000'
echo ""
echo "=========================================="
echo "Deployment Completed!"
echo ""
echo "Access your application at:"
echo "  https://legalintegrityanalytics.com"
echo ""
echo "Useful commands:"
echo "  View logs: docker-compose logs -f"
echo "  Restart: docker-compose restart"
echo "  Stop: docker-compose down"
echo "=========================================="
