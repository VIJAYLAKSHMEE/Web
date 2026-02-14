#!/bin/bash

# EC2 User Data Script - Automatic Setup for E-Commerce Website
# This script runs on first boot of the EC2 instance

# Update the system
echo "Updating system packages..."
yum update -y

# Install Nginx
echo "Installing Nginx..."
amazon-linux-extras install nginx1 -y

# Create directory for the website
echo "Creating website directory..."
mkdir -p /usr/share/nginx/html

# Set proper permissions
echo "Setting permissions..."
chmod -R 755 /usr/share/nginx/html

# Create a simple startup script for the website
cat > /usr/local/bin/deploy-ecommerce.sh << 'EOF'
#!/bin/bash

# This script deploys the e-commerce website to the EC2 instance

# Stop nginx first
systemctl stop nginx

# Copy website files (assuming they're in S3 or can be downloaded)
# For this example, we'll create a simple placeholder
cat > /usr/share/nginx/html/index.html << 'HTML'
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>ShopEasy - Your Online Store</title>
    <link rel="stylesheet" href="styles.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
</head>
<body>
    <header>
        <div class="container">
            <div class="logo">
                <h1>ShopEasy</h1>
            </div>
            <nav>
                <ul>
                    <li><a href="#">Home</a></li>
                    <li><a href="#products">Products</a></li>
                    <li><a href="#">About</a></li>
                    <li><a href="#">Contact</a></li>
                </ul>
            </nav>
            <div class="cart-icon" onclick="toggleCart()">
                <i class="fas fa-shopping-cart"></i>
                <span id="cart-count">0</span>
            </div>
        </div>
    </header>

    <section class="hero">
        <div class="hero-content">
            <h2>Welcome to ShopEasy</h2>
            <p>Discover amazing products at great prices</p>
            <a href="#products" class="btn">Shop Now</a>
        </div>
    </section>

    <section id="products" class="products-section">
        <div class="container">
            <h2>Our Products</h2>
            <div id="products-grid" class="products-grid">
                <!-- Products will be dynamically inserted here -->
            </div>
        </div>
    </section>

    <div id="cart-modal" class="cart-modal">
        <div class="cart-content">
            <div class="cart-header">
                <h3>Shopping Cart</h3>
                <span class="close-cart" onclick="toggleCart()">&times;</span>
            </div>
            <div id="cart-items" class="cart-items">
                <div class="empty-cart">
                    <i class="fas fa-shopping-cart"></i>
                    <p>Your cart is empty</p>
                </div>
            </div>
            <div class="cart-footer">
                <div class="cart-total">
                    <span>Total:</span>
                    <span id="cart-total">$0.00</span>
                </div>
                <button class="btn-checkout" onclick="checkout()">Checkout</button>
                <button class="btn-clear" onclick="clearCart()">Clear Cart</button>
            </div>
        </div>
    </div>

    <footer>
        <div class="container">
            <p>&copy; 2024 ShopEasy. All rights reserved.</p>
            <div class="social-links">
                <a href="#"><i class="fab fa-facebook"></i></a>
                <a href="#"><i class="fab fa-twitter"></i></a>
                <a href="#"><i class="fab fa-instagram"></i></a>
            </div>
        </div>
    </footer>

    <script src="products.js"></script>
    <script src="script.js"></script>
</body>
</html>
HTML

# Copy the JavaScript and CSS files
# Note: In a real deployment, these would be downloaded from S3 or a git repository

# Start nginx
systemctl start nginx

# Enable nginx to start on boot
systemctl enable nginx

echo "Website deployed successfully!"
EOF

chmod +x /usr/local/bin/deploy-ecommerce.sh

# Create nginx configuration
cat > /etc/nginx/nginx.conf << 'EOF'
user nginx;
worker_processes auto;
error_log /var/log/nginx/error.log;
pid /run/nginx.pid;

events {
    worker_connections 1024;
}

http {
    log_format main '$remote_addr - $remote_user [$time_local] "$request" '
                    '$status $body_bytes_sent "$http_referer" '
                    '"$http_user_agent" "$http_x_forwarded_for"';

    access_log /var/log/nginx/access.log main;

    sendfile on;
    tcp_nopush on;
    tcp_nodelay on;
    keepalive_timeout 65;
    types_hash_max_size 2048;

    include /etc/nginx/mime.types;
    default_type application/octet-stream;

    server {
        listen 80;
        server_name _;
        root /usr/share/nginx/html;
        index index.html;

        location / {
            try_files $uri $uri/ =404;
        }

        location ~* \.(js|css|png|jpg|jpeg|gif|ico|svg|woff|woff2)$ {
            expires 1y;
            add_header Cache-Control "public, immutable";
        }

        error_page 404 /404.html;
        error_page 500 502 503 504 /50x.html;
    }
}
EOF

# Start and enable nginx
echo "Starting Nginx..."
systemctl start nginx
systemctl enable nginx

# Configure firewall
echo "Configuring firewall..."
systemctl enable firewalld
systemctl start firewalld
firewall-cmd --permanent --add-service=http
firewall-cmd --permanent --add-service=https
firewall-cmd --reload

echo "EC2 setup completed successfully!"
