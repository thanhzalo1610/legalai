# LegalAI Application - .NET Core 8

Ứng dụng Legal AI chạy trên .NET Core 8, deploy tại https://legalintegrityanalytics.com

## Thông tin

- **Framework**: ASP.NET Core 8.0
- **Database**: PostgreSQL
- **Domain**: https://legalintegrityanalytics.com
- **GitHub**: https://github.com/thanhzalo1610/legalai

---

## Hướng dẫn Deploy lên Ubuntu Server

### Yêu cầu
- Ubuntu Server 20.04 hoặc mới hơn
- Quyền sudo
- Domain đã trỏ về IP server

### Bước 1: SSH vào server

```bash
ssh ubuntu@your-server-ip
```

### Bước 2: Clone repository

```bash
cd /var/www
sudo git clone https://github.com/thanhzalo1610/legalai.git
cd legalai
```

### Bước 3: Chạy script deploy

```bash
chmod +x deploy.sh
sudo ./deploy.sh
```

Script sẽ tự động:
- Cài đặt .NET Core 8 Runtime
- Cài đặt và cấu hình Nginx
- Tạo systemd service
- Cấu hình firewall
- Khởi động ứng dụng

### Bước 4: Kiểm tra

```bash
# Kiểm tra service
sudo systemctl status legalai

# Xem logs
sudo journalctl -u legalai -f

# Test local
curl http://localhost:5000
curl http://localhost
```

---

## Cấu hình Cloudflare

### DNS Settings
1. Đăng nhập Cloudflare
2. Vào DNS → Records
3. Thêm A record:
   - Type: **A**
   - Name: **@**
   - Content: **[IP server của bạn]**
   - Proxy status: **Proxied** (orange cloud)
4. Thêm CNAME cho www:
   - Type: **CNAME**
   - Name: **www**
   - Content: **legalintegrityanalytics.com**
   - Proxy status: **Proxied**

### SSL/TLS Settings
1. Vào SSL/TLS → Overview
2. Chọn mode: **Flexible** (tạm thời)
3. Sau khi cài SSL certificate, đổi thành **Full (strict)**

---

## Quản lý Application

### Xem logs
```bash
# Logs realtime
sudo journalctl -u legalai -f

# Logs 100 dòng cuối
sudo journalctl -u legalai -n 100

# Logs từ hôm nay
sudo journalctl -u legalai --since today
```

### Restart application
```bash
sudo systemctl restart legalai
```

### Stop application
```bash
sudo systemctl stop legalai
```

### Start application
```bash
sudo systemctl start legalai
```

### Kiểm tra status
```bash
sudo systemctl status legalai
```

### Update code mới
```bash
cd /var/www/legalai
sudo git pull origin main
sudo systemctl restart legalai
```

---

## Cài đặt SSL Certificate (Khuyến nghị)

### Sử dụng Let's Encrypt

```bash
# Cài Certbot
sudo apt install -y certbot python3-certbot-nginx

# Lấy certificate
sudo certbot --nginx -d legalintegrityanalytics.com -d www.legalintegrityanalytics.com

# Test auto-renewal
sudo certbot renew --dry-run
```

### Sau khi cài SSL
1. Vào Cloudflare → SSL/TLS
2. Đổi mode thành **Full (strict)**

---

## Troubleshooting

### Lỗi 521 - Web server is down

```bash
# Kiểm tra Nginx
sudo systemctl status nginx
sudo nginx -t
sudo systemctl restart nginx

# Kiểm tra application
sudo systemctl status legalai
sudo journalctl -u legalai -n 50
```

### Application không start

```bash
# Xem logs chi tiết
sudo journalctl -u legalai -n 100 --no-pager

# Kiểm tra file DLL
ls -la /var/www/legalai/LegalAI_Offical.dll

# Kiểm tra quyền
sudo chown -R www-data:www-data /var/www/legalai
```

### Port đã được sử dụng

```bash
# Kiểm tra process đang dùng port 5000
sudo lsof -i :5000
sudo netstat -tlnp | grep 5000

# Kill process nếu cần
sudo kill -9 [PID]
```

### Database connection error

- Kiểm tra connection string trong `appsettings.production.json`
- Đảm bảo server có thể kết nối đến database
- Kiểm tra firewall của database server

### Nginx error

```bash
# Xem error logs
sudo tail -f /var/log/nginx/error.log

# Xem access logs
sudo tail -f /var/log/nginx/access.log

# Test config
sudo nginx -t
```

---

## Cấu hình

File cấu hình chính: `appsettings.production.json`

```json
{
  "ConnectionStrings": {
    "DefaultConnection": "Host=...;Port=5432;Database=...;Username=...;Password=..."
  },
  "Jwt": {
    "Issuer": "https://legalintegrityanalytics.com"
  }
}
```

---

## Monitoring

### Kiểm tra resource usage

```bash
# CPU và Memory
top
htop

# Disk space
df -h

# Memory usage
free -h
```

### Kiểm tra logs size

```bash
# Logs của systemd
sudo journalctl --disk-usage

# Cleanup old logs (giữ 7 ngày)
sudo journalctl --vacuum-time=7d
```

---

## Backup

### Backup application

```bash
cd /var/www
sudo tar -czf legalai-backup-$(date +%Y%m%d).tar.gz legalai/
```

### Backup database

```bash
pg_dump -h [host] -U [user] -d [database] > backup-$(date +%Y%m%d).sql
```

---

## Cấu trúc thư mục

```
/var/www/legalai/
├── LegalAI_Offical.dll          # Main application
├── appsettings.json             # Development config
├── appsettings.production.json  # Production config
├── wwwroot/                     # Static files
├── deploy.sh                    # Deploy script
├── legalai.service             # Systemd service file
└── nginx-site.conf             # Nginx configuration
```

---

## Liên hệ

Nếu gặp vấn đề:
1. Kiểm tra logs: `sudo journalctl -u legalai -f`
2. Kiểm tra Nginx: `sudo tail -f /var/log/nginx/error.log`
3. Kiểm tra system: `sudo journalctl -xe`
