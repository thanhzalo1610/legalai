#!/bin/bash

# Script khắc phục lỗi Cloudflare 521

echo "=========================================="
echo "Fixing Cloudflare 521 Error"
echo "=========================================="

# Stop services
echo "Step 1: Stopping services..."
sudo systemctl stop legalai
sudo systemctl stop nginx

# Check and kill processes on ports
echo ""
echo "Step 2: Checking ports..."
sudo lsof -ti:5000 | xargs -r sudo kill -9
sudo lsof -ti:80 | xargs -r sudo kill -9

# Reinstall Nginx config
echo ""
echo "Step 3: Reconfiguring Nginx..."
sudo tee /etc/nginx/sites-available/legalai > /dev/null <<'EOF'
server {
    listen 80 default_server;
    listen [::]:80 default_server;
    server_name legalintegrityanalytics.com www.legalintegrityanalytics.com _;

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
        proxy_pass http://127.0.0.1:5000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection keep-alive;
        proxy_set_header Host $host;
        proxy_cache_bypass $http_upgrade;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        
        proxy_connect_timeout 600;
        proxy_send_timeout 600;
        proxy_read_timeout 600;
        send_timeout 600;
        
        proxy_buffering off;
        proxy_request_buffering off;
        
        client_max_body_size 100M;
    }
}
EOF

# Enable site
sudo ln -sf /etc/nginx/sites-available/legalai /etc/nginx/sites-enabled/
sudo rm -f /etc/nginx/sites-enabled/default

# Test Nginx
echo ""
echo "Step 4: Testing Nginx configuration..."
sudo nginx -t

# Restart services
echo ""
echo "Step 5: Starting services..."
sudo systemctl start legalai
sleep 3
sudo systemctl start nginx

# Check status
echo ""
echo "Step 6: Checking status..."
echo "LegalAI Service:"
sudo systemctl status legalai --no-pager | head -5
echo ""
echo "Nginx Service:"
sudo systemctl status nginx --no-pager | head -5
echo ""
echo "Listening Ports:"
sudo netstat -tlnp | grep -E ':80|:5000'

echo ""
echo "Step 7: Testing connections..."
echo "Testing localhost:5000..."
curl -I http://localhost:5000 2>&1 | head -3
echo ""
echo "Testing localhost:80..."
curl -I http://localhost 2>&1 | head -3

echo ""
echo "=========================================="
echo "Fix completed!"
echo ""
echo "If still error 521, check Cloudflare:"
echo "1. DNS: A record pointing to server IP"
echo "2. SSL/TLS: Set to Flexible mode"
echo "3. Firewall: No blocking rules"
echo "=========================================="
