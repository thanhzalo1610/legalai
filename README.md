# LegalAI Application

Legal AI application deployed at https://legalintegrityanalytics.com

## Deployment Instructions

### Prerequisites
- Linux server with Docker and Docker Compose installed
- Domain configured with Cloudflare

### Quick Deploy

1. Clone the repository:
```bash
git clone https://github.com/thanhzalo1610/legalai.git
cd legalai
```

2. Run deployment script:
```bash
chmod +x deploy.sh
sudo ./deploy.sh
```

3. Access the application:
- Website: https://legalintegrityanalytics.com

### Manual Deployment

1. Install Nginx:
```bash
sudo apt-get update
sudo apt-get install -y nginx
```

2. Configure Nginx:
```bash
sudo cp nginx.conf /etc/nginx/sites-available/legalai
sudo ln -s /etc/nginx/sites-available/legalai /etc/nginx/sites-enabled/
sudo rm /etc/nginx/sites-enabled/default
sudo nginx -t
sudo systemctl restart nginx
```

3. Start Docker containers:
```bash
sudo docker-compose build
sudo docker-compose up -d
```

### Management Commands

```bash
# View logs
sudo docker-compose logs -f

# Restart application
sudo docker-compose restart

# Stop application
sudo docker-compose down

# Rebuild and restart
sudo docker-compose up -d --build

# Check status
sudo docker-compose ps
sudo systemctl status nginx
```

### Cloudflare Configuration

1. **DNS Settings:**
   - A record pointing to your server IP
   - Proxy status: Proxied (orange cloud)

2. **SSL/TLS:**
   - Mode: Flexible (or Full after installing SSL certificate)

3. **Firewall:**
   - Ensure no rules blocking legitimate traffic

### Troubleshooting

#### Error 521 (Web server is down)
```bash
# Check Nginx
sudo systemctl status nginx
sudo nginx -t

# Check Docker
sudo docker-compose ps
sudo docker-compose logs

# Restart services
sudo systemctl restart nginx
sudo docker-compose restart
```

#### Check ports
```bash
sudo netstat -tlnp | grep -E ':80|:3000'
```

#### Test locally
```bash
curl http://localhost:3000
curl http://localhost
```

### SSL Certificate (Optional)

Install Let's Encrypt certificate:
```bash
sudo apt-get install -y certbot python3-certbot-nginx
sudo certbot --nginx -d legalintegrityanalytics.com -d www.legalintegrityanalytics.com
```

After installing SSL, change Cloudflare SSL mode to "Full" or "Full (strict)".

## Configuration

Application configuration is in `appsettings.production.json`:
- Database connection strings
- JWT settings
- Email configuration
- API keys

## Tech Stack

- ASP.NET Core 8.0
- PostgreSQL
- Docker
- Nginx
- Cloudflare

## License

Proprietary
