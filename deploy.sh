#!/bin/bash

echo "=========================================="
echo "Deploying LegalAI Application"
echo "Domain: legalintegrityanalytics.com"
echo "=========================================="

# Install required packages
echo "Step 1: Installing required packages..."
sudo apt-get update
sudo apt-get install -y nginx

# Configure Nginx
echo "Step 2: Configuring Nginx..."
sudo cp nginx.conf /etc/nginx/sites-available/legalai
sudo ln -sf /etc/nginx/sites-available/legalai /etc/nginx/sites-enabled/
sudo rm -f /etc/nginx/sites-enabled/default

# Test Nginx configuration
echo "Step 3: Testing Nginx configuration..."
sudo nginx -t

# Restart Nginx
echo "Step 4: Restarting Nginx..."
sudo systemctl restart nginx
sudo systemctl enable nginx

# Configure firewall
echo "Step 5: Configuring firewall..."
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw allow 3000/tcp
sudo ufw --force enable

# Stop old containers
echo "Step 6: Stopping old containers..."
sudo docker-compose down 2>/dev/null || true

# Build and start Docker containers
echo "Step 7: Building Docker image..."
sudo docker-compose build

echo "Step 8: Starting containers..."
sudo docker-compose up -d

# Wait for containers to start
echo "Step 9: Waiting for containers to start..."
sleep 10

# Check status
echo "Step 10: Checking status..."
echo ""
echo "Nginx status:"
sudo systemctl status nginx --no-pager | head -3
echo ""
echo "Docker containers:"
sudo docker-compose ps
echo ""
echo "Listening ports:"
sudo netstat -tlnp | grep -E ':80|:3000'

echo ""
echo "=========================================="
echo "Deployment completed!"
echo "Website: https://legalintegrityanalytics.com"
echo "=========================================="
echo ""
echo "Useful commands:"
echo "  View logs: sudo docker-compose logs -f"
echo "  Restart: sudo docker-compose restart"
echo "  Stop: sudo docker-compose down"
