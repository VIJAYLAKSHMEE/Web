# E-Commerce Website Deployment Guide

This guide provides step-by-step instructions for deploying the e-commerce website to an AWS EC2 instance using DevOps practices.

## Prerequisites

- AWS Account
- Basic knowledge of AWS services
- SSH client (Terminal on Mac/Linux or PuTTY on Windows)

## Deployment Steps

### Step 1: Launch EC2 Instance

1. Log in to AWS Console
2. Navigate to EC2 Dashboard
3. Click "Launch Instance"
4. Select "Amazon Linux 2 AMI" (Free tier eligible)
5. Choose instance type: t2.micro (Free tier)
6. Configure instance details:
   - Network: Default VPC
   - Subnet: Default subnet
   - Auto-assign Public IP: Enable
7. Add storage: Default 8 GiB
8. Add tags: Name = ecommerce-web
9. Configure Security Group:
   - Type: HTTP (Port 80)
   - Type: HTTPS (Port 443) - Optional
   - Type: SSH (Port 22) - Your IP only
10. Review and Launch
11. Create or select key pair and download it

### Step 2: User Data Script (Automatic Setup)

The `user-data.sh` script automates the following:
- Updates system packages
- Installs Nginx web server
- Creates website directory
- Configures Nginx
- Sets up firewall rules
- Enables Nginx to start on boot

To use:
1. During instance launch, expand "Advanced Details"
2. Paste the contents of `user-data.sh` in "User data" field
3. Complete the launch

### Step 3: Connect to EC2 Instance

```
bash
# Change key file permissions
chmod 400 your-key-pair.pem

# Connect to instance
ssh -i your-key-pair.pem ec2-user@your-public-ip
```

### Step 4: Manual Deployment (Alternative)

If you didn't use User Data:

```
bash
# Update system
sudo yum update -y

# Install Nginx
sudo amazon-linux-extras install nginx1 -y

# Start Nginx
sudo systemctl start nginx
sudo systemctl enable nginx

# Upload website files
# Option 1: Using SCP
scp -i your-key.pem * ec2-user@your-public-ip:/usr/share/nginx/html/

# Option 2: Using S3
# Upload files to S3 bucket, then download on EC2
aws s3 sync s3://your-bucket-name /usr/share/nginx/html/
```

### Step 5: Verify Deployment

1. Open browser and navigate to: `http://your-public-ip`
2. You should see the ShopEasy e-commerce website
3. Test the functionality:
   - Browse products
   - Add items to cart
   - View cart
   - Complete checkout

## DevOps Best Practices Implemented

### 1. Infrastructure as Code (IaC)
- User data script automates server setup
- Configuration files version controlled

### 2. Automation
- Automated deployment on first boot
- Nginx auto-start on system boot
- Firewall configuration automated

### 3. Security
- Security groups for access control
- Firewall (firewalld) enabled
- HTTP security headers configured

### 4. Performance
- Gzip compression enabled
- Static asset caching configured
- Worker process optimization

### 5. Monitoring
- Nginx access and error logs enabled
- Log format includes response times

## Optional: CI/CD Pipeline Setup

For continuous deployment, you can set up:

1. **CodePipeline**: Automate builds and deployments
2. **S3 + CloudFront**: For static website hosting
3. **Elastic Beanstalk**: For managed deployment

### Example: S3 + CloudFront (Static Hosting)

1. Create S3 bucket
2. Upload website files
3. Enable static website hosting
4. Configure bucket policy for public access
5. Create CloudFront distribution
6. Point domain to CloudFront URL

## Troubleshooting

### Nginx not starting
```
bash
# Check nginx status
sudo systemctl status nginx

# Check nginx logs
sudo tail -f /var/log/nginx/error.log

# Test nginx configuration
sudo nginx -t
```

### Website not accessible
1. Check Security Group inbound rules
2. Verify firewall is running
3. Check nginx is listening on port 80
```
bash
sudo netstat -tlnp | grep :80
```

### Permission issues
```
bash
sudo chown -R nginx:nginx /usr/share/nginx/html
sudo chmod -R 755 /usr/share/nginx/html
```

## File Structure

```
ecommerce-web/
├── index.html          # Main HTML file
├── styles.css         # CSS styles
├── script.js          # JavaScript functionality
├── products.js        # Product data
├── user-data.sh       # EC2 automatic setup script
├── nginx.conf         # Nginx configuration
└── DEPLOYMENT.md     # This file
```

## Support

For issues or questions:
- Check Nginx logs: `/var/log/nginx/`
- Check system logs: `journalctl -xe`
- Review AWS EC2 documentation

## License

This project is open source and available under the MIT License.
