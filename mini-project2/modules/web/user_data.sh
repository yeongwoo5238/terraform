#!/bin/bash
dnf update -y
dnf install -y httpd php php-mysqlnd
systemctl start httpd
systemctl enable httpd

cat << 'PHP' > /var/www/html/index.php
<?php
echo "<h1>3-Tier Web Server</h1>";
echo "<p>Server Hostname: " . gethostname() . "</p>";
?>
PHP