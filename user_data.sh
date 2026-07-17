#!/bin/bash
set -e
echo '<!DOCTYPE html>
<html>
<head><title>LAMP with Yandex Object Storage</title></head>
<body>
<h1>Hello from Instance Group</h1>
<p>Hostname: '$(hostname)'</p>
<p><img src="${image_url}" alt="Image from bucket" width="400"></p>
</body>
</html>' > /var/www/html/index.html
systemctl enable httpd
systemctl start httpd