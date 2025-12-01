#!/bin/bash

# Script kiểm tra trạng thái hệ thống

echo "=========================================="
echo "System Status Check"
echo "=========================================="

echo ""
echo "1. Checking .NET Runtime..."
dotnet --list-runtimes || echo "ERROR: .NET not found"

echo ""
echo "2. Checking LegalAI Service..."
sudo systemctl status legalai --no-pager | head -10

echo ""
echo "3. Checking Nginx Service..."
sudo systemctl status nginx --no-pager | head -5

echo ""
echo "4. Checking Listening Ports..."
sudo netstat -tlnp | grep -E ':80|:5000'

echo ""
echo "5. Testing Local Connection..."
echo "Testing port 5000:"
curl -I http://localhost:5000 2>&1 | head -5
echo ""
echo "Testing port 80:"
curl -I http://localhost 2>&1 | head -5

echo ""
echo "6. Checking Nginx Configuration..."
sudo nginx -t

echo ""
echo "7. Recent Application Logs..."
sudo journalctl -u legalai -n 20 --no-pager

echo ""
echo "8. Recent Nginx Error Logs..."
sudo tail -20 /var/log/nginx/error.log

echo ""
echo "=========================================="
echo "Check completed!"
echo "=========================================="
