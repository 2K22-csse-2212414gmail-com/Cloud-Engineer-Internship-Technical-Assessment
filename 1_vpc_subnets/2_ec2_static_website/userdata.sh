#!/bin/bash
apt-get update -y
apt-get install -y nginx
cat > /var/www/html/index.html <<'EOF'
<!doctype html>
<html>
<head><title>Resume</title></head>
<body>
<h1>Your Name</h1>
<p>Summary / Resume content here</p>
</body>
</html>
EOF
systemctl enable nginx
systemctl restart nginx
# SSH hardening - disable password auth (note: keep key access)
sed -i 's/^#PasswordAuthentication yes/PasswordAuthentication no/' /etc/ssh/sshd_config || true
systemctl restart sshd || true