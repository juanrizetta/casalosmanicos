#!/bin/bash

# VPS Initialization Script for "Casa Los Manicos"
# Targeted for Ubuntu 20.04/22.04+
# This script is idempotent and handles user creation, git sync, and SSL.
#
# Git access uses a read-only SSH deploy key (no tokens stored on disk).
# On the first run the script generates the key, prints it and stops:
# add it at GitHub > repo > Settings > Deploy keys (read-only) and re-run.

set -e

# Configuration
DOMAIN="casalosmanicos.es"
EMAIL="casalosmanicos@gmail.com"
NEW_USER="juanri"
GITHUB_REPO="juanrizetta/casalosmanicos"
# SSH host alias so this deploy key never clashes with the user's own GitHub keys
SSH_HOST_ALIAS="github-casalosmanicos"
REPO_URL="git@$SSH_HOST_ALIAS:$GITHUB_REPO.git"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${GREEN}Starting Robust VPS Initialization...${NC}"

# 1. Create User
if ! id "$NEW_USER" &>/dev/null; then
    sudo adduser --disabled-password --gecos "" "$NEW_USER"
    sudo usermod -aG sudo "$NEW_USER"
fi
USER_HOME="/home/$NEW_USER"
PROJECT_DIR="$USER_HOME/appl/casalosmanicos"

# 2. Dependencies
sudo apt-get update
sudo apt-get install -y git nginx ufw certbot python3-certbot-nginx dnsutils curl openssh-client

# 3. Firewall ('Nginx Full' already covers 80/tcp and 443/tcp)
sudo ufw allow 'OpenSSH'
sudo ufw allow 'Nginx Full'
if [[ $(sudo ufw status | grep "Status: active") == "" ]]; then echo "y" | sudo ufw enable; fi

# 4. Deploy key (read-only SSH access to the repo)
SSH_DIR="$USER_HOME/.ssh"
DEPLOY_KEY="$SSH_DIR/id_ed25519_casalosmanicos_deploy"
SSH_CONFIG="$SSH_DIR/config"

sudo -u "$NEW_USER" mkdir -p "$SSH_DIR"
sudo chmod 700 "$SSH_DIR"

if [ ! -f "$DEPLOY_KEY" ]; then
    sudo -u "$NEW_USER" ssh-keygen -t ed25519 -N "" -q -C "deploy@$(hostname)" -f "$DEPLOY_KEY"
fi

if ! sudo grep -q "^Host $SSH_HOST_ALIAS\$" "$SSH_CONFIG" 2>/dev/null; then
    sudo -u "$NEW_USER" tee -a "$SSH_CONFIG" >/dev/null <<EOF

Host $SSH_HOST_ALIAS
    HostName github.com
    User git
    IdentityFile $DEPLOY_KEY
    IdentitiesOnly yes
    StrictHostKeyChecking accept-new
EOF
    sudo chmod 600 "$SSH_CONFIG"
fi

# 'ssh -T' always exits 1 against GitHub, so check the greeting instead
if ! sudo -u "$NEW_USER" ssh -T "git@$SSH_HOST_ALIAS" 2>&1 | grep -q "successfully authenticated"; then
    echo -e "${YELLOW}The deploy key is not authorized on GitHub yet.${NC}"
    echo -e "Add this key at https://github.com/$GITHUB_REPO/settings/keys (Deploy keys, read-only):\n"
    sudo cat "$DEPLOY_KEY.pub"
    echo -e "\nThen re-run this script."
    exit 1
fi

# 5. Git Sync
# Nginx only needs to traverse these dirs; do not open the whole tree to other users.
sudo mkdir -p "$USER_HOME/appl"
sudo chown "$NEW_USER:$NEW_USER" "$USER_HOME/appl"
sudo chmod o+x "$USER_HOME" "$USER_HOME/appl"

if [ ! -d "$PROJECT_DIR" ]; then
    sudo -u "$NEW_USER" git clone "$REPO_URL" "$PROJECT_DIR"
else
    # Replaces an old HTTPS remote that had a token embedded in the URL
    sudo -u "$NEW_USER" git -C "$PROJECT_DIR" remote set-url origin "$REPO_URL"
    sudo -u "$NEW_USER" git -C "$PROJECT_DIR" pull
fi

# 6. Nginx Configuration (Idempotent for SSL)
WEB_ROOT="/var/www/$DOMAIN"
CONF_FILE="/etc/nginx/sites-available/$DOMAIN"

# Remove existing root if not a link
if [ -e "$WEB_ROOT" ] && [ ! -L "$WEB_ROOT" ]; then sudo rm -rf "$WEB_ROOT"; fi
sudo ln -sfn "$PROJECT_DIR/public" "$WEB_ROOT"

# Only write base config if it doesn't have SSL managed by certbot yet
if ! grep -q "managed by Certbot" "$CONF_FILE" 2>/dev/null; then
    echo -e "${GREEN}Writing base Nginx configuration...${NC}"
    sudo tee "$CONF_FILE" <<EOF
server {
    listen 80 default_server;
    listen [::]:80 default_server;
    server_name $DOMAIN www.$DOMAIN;
    root $WEB_ROOT;
    index index.html;
    location / { try_files \$uri \$uri/ =404; }
    location ~* \.(js|css|png|jpg|jpeg|gif|ico|svg)$ {
        expires 30d;
        add_header Cache-Control "public, no-transform";
    }
}
EOF
else
    echo -e "${NC}Nginx config already contains SSL (managed by Certbot). Skipping overwrite.${NC}"
fi

# 7. Enable site
sudo ln -sf "$CONF_FILE" /etc/nginx/sites-enabled/
sudo rm -f /etc/nginx/sites-enabled/default || true
sudo nginx -t && sudo systemctl reload nginx

# 8. SSL - Certbot
echo -e "${GREEN}Verifying SSL status...${NC}"
# Diagnostics only: a failed lookup must not abort the script under 'set -e'
PUBLIC_IP=$(curl -s --max-time 10 https://ifconfig.me || echo "unknown")
DNS_IP=$(dig +short "$DOMAIN" | tail -n1 || true)

echo -e "Server IP: $PUBLIC_IP | Domain $DOMAIN points to: ${DNS_IP:-unknown}"

CERT_PATH="/etc/letsencrypt/live/$DOMAIN/cert.pem"
if sudo test -f "$CERT_PATH"; then
    echo -e "${NC}Checking certificate expiration for $DOMAIN...${NC}"
    # Check if the certificate expires in the next 30 days (2592000 seconds)
    if sudo openssl x509 -checkend 2592000 -noout -in "$CERT_PATH"; then
        echo -e "${GREEN}Certificate is still valid for more than 30 days. Skipping renewal.${NC}"
    else
        echo -e "${YELLOW}Certificate expires in less than 30 days. Renewing...${NC}"
        sudo certbot renew --cert-name "$DOMAIN" --non-interactive
    fi
else
    echo -e "${YELLOW}No certificate found. Requesting new one...${NC}"
    sudo certbot --nginx -d "$DOMAIN" -d "www.$DOMAIN" --non-interactive --agree-tos -m "$EMAIL" --redirect || echo -e "${RED}Certbot failed. Check DNS propagation.${NC}"
fi

# 9. Automatic renewal
# The Ubuntu certbot package ships a systemd timer that renews twice a day.
# A deploy hook (owned by root, outside the repo) reloads Nginx after each renewal.
HOOK_FILE="/etc/letsencrypt/renewal-hooks/deploy/reload-nginx.sh"
sudo mkdir -p "$(dirname "$HOOK_FILE")"
printf '#!/bin/sh\nsystemctl reload nginx\n' | sudo tee "$HOOK_FILE" >/dev/null
sudo chmod 755 "$HOOK_FILE"
sudo systemctl enable --now certbot.timer

# Remove the old root cron job that ran a script from the (user-writable) repo
if sudo crontab -l 2>/dev/null | grep -q "refresh_cert.sh"; then
    sudo crontab -l 2>/dev/null | grep -v "refresh_cert.sh" | sudo crontab -
    echo -e "${GREEN}Removed legacy refresh_cert.sh cron job.${NC}"
fi

sudo systemctl reload nginx

echo -e "${GREEN}Done! Try visiting https://$DOMAIN${NC}"
echo -e "Diagnostics: sudo ss -tulpn | grep nginx   |   systemctl list-timers certbot.timer"
