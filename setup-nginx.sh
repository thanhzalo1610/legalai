#!/bin/bash

# Setup Nginx for LegalAI
# Domain: legalintegrityanalytics.com

set -e

echo "=========================================="
echo "Setting up Nginx"
echo "Domain: legalintegrityanalytics.com"
echo "=========================================="

# Install Nginx
if ! command -v nginx &> /dev/null; then
    echo "Installing Nginx..."
    sudo apt-get update
    sudo apt-get install -y nginx
else
    echo "Nginx already installed"
fi

# Create Nginx configuration
echo ""
echo "Creating Nginx configuration..."
sudo tee /etc/nginx/sites-available/legalai > /dev/null <<'EOF'
server {
    listen 80;
    listen [::]:80;
    server_name legalintegrityanalytics.com www.legalintegrityanalytics.com;

    # Cloudflare Real IP
    set_real_ip_from 173.245.48.0/20;
    set_real_ip_from 103.21.244.0/22;
    set_real_ip_from 103.22.200.0/22;
    set_real_ip_from 103.31.4.0/22;
    set_real_ip_from 141.101.64.0/18;
    set_real_ip_from 108.162.192.0/18;
    set_real_ip_from 190.93.240.0/20;
    set_real_ip_from 188.114.96.0/20;
    set_real_ip_from 197.234.240.0/22;
    set_real_ip_from 198.41.128.0/17;
    set_real_ip_from 162.158.0.0/15;
    set_real_ip_from 104.16.0.0/13;
    set_real_ip_from 104.24.0.0/14;
    set_real_ip_from 172.64.0.0/13;
    set_real_ip_from 131.0.72.0/22;
    real_ip_header CF-Connecting-IP;

    location / {
        proxy_pass http://localhost:5000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection keep-alive;
        proxy_set_header Host $host;
        proxy_cache_bypass $http_upgrade;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        
        # Timeout settings
        proxy_connect_timeout 600;
        proxy_send_timeout 600;
        proxy_read_timeout 600;
        send_timeout 600;
        
        # Buffer settings
        proxy_buffering off;
        proxy_request_buffering off;
        
        # Size limits
        client_max_body_size 100M;
    }
}
EOF

# Enable site
echo ""
echo "Enabling site..."
sudo ln -sf /etc/nginx/sites-available/legalai /etc/nginx/sites-enabled/
sudo rm -f /etc/nginx/sites-enabled/default

# Test configuration
echo ""
echo "Testing Nginx configuration..."
sudo nginx -t

# Configure firewall
echo ""
echo "Configuring firewall..."
sudo ufw allow 22/tcp
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw --force enable

# Restart Nginx
echo ""
echo "Restarting Nginx..."
sudo systemctl restart nginx
sudo systemctl enable nginx

# Check status
echo ""
echo "=========================================="
echo "Nginx Status"
echo "=========================================="
sudo systemctl status nginx --no-pager | head -5

echo ""
echo "Listening ports:"
sudo netstat -tlnp | grep -E ':80|:5000'

echo ""
echo "=========================================="
echo "Setup completed!"
echo ""
echo "Your application is now running at:"
echo "  https://legalintegrityanalytics.com"
echo ""
echo "Useful commands:"
echo "  View app logs: sudo journalctl -u legalai -f"
echo "  Restart app: sudo systemctl restart legalai"
echo "  View nginx logs: sudo tail -f /var/log/nginx/error.log"
echo "=========================================="
