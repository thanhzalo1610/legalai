# Hướng dẫn Deploy LegalAI lên Ubuntu Server

## Thông tin
- **GitHub**: https://github.com/thanhzalo1610/legalai
- **Domain**: https://legalintegrityanalytics.com
- **Framework**: .NET Core 8.0
- **Database**: PostgreSQL

---

## Bước 1: Chuẩn bị Server Ubuntu

### SSH vào server
```bash
ssh ubuntu@your-server-ip
```

### Cập nhật hệ thống
```bash
sudo apt update
sudo apt upgrade -y
```

### Cài đặt Docker và Docker Compose
```bash
# Cài Docker
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
sudo usermod -aG docker $USER

# Cài Docker Compose
sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose

# Kiểm tra
docker --version
docker-compose --version
```

### Cài đặt Nginx
```bash
sudo apt install -y nginx
sudo systemctl enable nginx
```

---

## Bước 2: Clone Repository

```bash
# Tạo thư mục
sudo mkdir -p /var/www
cd /var/www

# Clone code
sudo git clone https://github.com/thanhzalo1610/legalai.git
cd legalai

# Cấp quyền
sudo chown -R $USER:$USER /var/www/legalai
```

---

## Bước 3: Cấu hình Nginx

### Tạo file cấu hình Nginx
```bash
sudo nano /etc/nginx/sites-available/legalai
```

### Paste nội dung sau:
```nginx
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
        proxy_pass http://localhost:3000;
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
    }
}
```

### Enable site
```bash
sudo ln -sf /etc/nginx/sites-available/legalai /etc/nginx/sites-enabled/
sudo rm -f /etc/nginx/sites-enabled/default
sudo nginx -t
sudo systemctl restart nginx
```

---

## Bước 4: Cấu hình Firewall

```bash
sudo ufw allow 22/tcp
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw --force enable
sudo ufw status
```

---

## Bước 5: Deploy Application

### Chạy script deploy tự động
```bash
cd /var/www/legalai
chmod +x deploy.sh
sudo ./deploy.sh
```

### Hoặc chạy thủ công:
```bash
cd /var/www/legalai

# Build Docker image
sudo docker-compose build

# Start containers
sudo docker-compose up -d

# Kiểm tra
sudo docker-compose ps
sudo docker-compose logs -f
```

---

## Bước 6: Kiểm tra

### Kiểm tra services
```bash
# Nginx
sudo systemctl status nginx

# Docker containers
sudo docker ps

# Ports
sudo netstat -tlnp | grep -E ':80|:3000'

# Logs
sudo docker-compose logs -f legalai
```

### Test local
```bash
curl http://localhost:3000
curl http://localhost
```

---

## Bước 7: Cấu hình Cloudflare

### DNS Settings
1. Đăng nhập Cloudflare
2. Vào DNS settings
3. Thêm/Cập nhật A record:
   - Type: A
   - Name: @ (hoặc legalintegrityanalytics.com)
   - Content: [IP server của bạn]
   - Proxy status: Proxied (orange cloud)
4. Thêm CNAME cho www:
   - Type: CNAME
   - Name: www
   - Content: legalintegrityanalytics.com
   - Proxy status: Proxied

### SSL/TLS Settings
1. Vào SSL/TLS → Overview
2. Chọn mode: **Flexible** (tạm thời)
3. Sau khi cài SSL certificate trên server, đổi thành **Full** hoặc **Full (strict)**

### Firewall Rules
- Kiểm tra không có rule nào block traffic
- Tắt "Under Attack Mode" nếu đang bật

---

## Bước 8: Cài SSL Certificate (Optional nhưng khuyến nghị)

```bash
# Cài Certbot
sudo apt install -y certbot python3-certbot-nginx

# Lấy certificate
sudo certbot --nginx -d legalintegrityanalytics.com -d www.legalintegrityanalytics.com

# Auto renew
sudo certbot renew --dry-run
```

### Sau khi cài SSL:
1. Vào Cloudflare → SSL/TLS
2. Đổi mode thành **Full (strict)**

---

## Quản lý Application

### Xem logs
```bash
sudo docker-compose logs -f
sudo docker-compose logs -f legalai
```

### Restart
```bash
sudo docker-compose restart
```

### Stop
```bash
sudo docker-compose down
```

### Update code mới
```bash
cd /var/www/legalai
sudo git pull origin main
sudo docker-compose down
sudo docker-compose build
sudo docker-compose up -d
```

### Rebuild hoàn toàn
```bash
sudo docker-compose down
sudo docker-compose build --no-cache
sudo docker-compose up -d
```

---

## Troubleshooting

### Lỗi 521 (Web server is down)
```bash
# Kiểm tra Nginx
sudo systemctl status nginx
sudo nginx -t
sudo systemctl restart nginx

# Kiểm tra Docker
sudo docker-compose ps
sudo docker-compose logs

# Kiểm tra port
sudo netstat -tlnp | grep 3000
```

### Container không start
```bash
# Xem logs chi tiết
sudo docker-compose logs legalai

# Kiểm tra file config
cat appsettings.production.json

# Restart
sudo docker-compose restart
```

### Database connection error
- Kiểm tra IP database trong appsettings.production.json
- Đảm bảo server có thể kết nối đến database
- Kiểm tra firewall của database server

### Port đã được sử dụng
```bash
# Kiểm tra process đang dùng port 3000
sudo lsof -i :3000
sudo kill -9 [PID]
```

---

## Monitoring

### Kiểm tra resource usage
```bash
# CPU và Memory
docker stats

# Disk space
df -h

# Logs size
du -sh /var/lib/docker
```

### Cleanup
```bash
# Xóa unused images
sudo docker system prune -a

# Xóa logs cũ
sudo docker-compose logs --tail=100 > /dev/null
```

---

## Liên hệ

Nếu gặp vấn đề, kiểm tra:
1. Logs: `sudo docker-compose logs -f`
2. Nginx error: `sudo tail -f /var/log/nginx/error.log`
3. System logs: `sudo journalctl -xe`
