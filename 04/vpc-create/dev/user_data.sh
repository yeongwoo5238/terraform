#!/bin/bash
dnf install -y httpd
echo WEB > /var/www/index.html
systemctl enable --now httpd