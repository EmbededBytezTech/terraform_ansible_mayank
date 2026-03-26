#!/bin/bash
sudo apt-get update
sudo apt-get install -y nginx
echo "<h1>Deployment Successful</h1>" | sudo tee /var/www/html/index.html