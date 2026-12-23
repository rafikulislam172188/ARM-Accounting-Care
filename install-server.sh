#!/bin/bash
# Ubuntu 24.04 বা নতুন LTS সার্ভারে একবার চালান:  sudo bash install-server.sh erp.আপনার-ডোমেইন.com
set -euo pipefail
cd "$(dirname "$0")"
DOMAIN="${1:-}"
[[ $EUID -eq 0 ]] || { echo "sudo দিয়ে চালান"; exit 1; }
[[ "$DOMAIN" =~ ^([a-zA-Z0-9]([a-zA-Z0-9-]*[a-zA-Z0-9])?\.)+[a-zA-Z]{2,}$ ]] || { echo "ব্যবহার: sudo bash install-server.sh erp.example.com"; exit 1; }
if ! docker compose version >/dev/null 2>&1; then
  apt-get update && apt-get install -y docker.io docker-compose-v2
  systemctl enable --now docker
fi
rand() { od -An -N"$1" -tx1 /dev/urandom | tr -d ' \n'; }
if [[ ! -f .env ]]; then
  (umask 077; printf 'POSTGRES_PASSWORD=%s\nDOMAIN=%s\nCOMPOSE_PROFILES=online\nSETUP_CODE=%s\n' "$(rand 24)" "$DOMAIN" "$(rand 5)" > .env)
fi
mkdir -p backups
docker compose up -d --build
echo
echo "ঠিকানা:      https://$(sed -n 's/^DOMAIN=//p' .env)"
echo "সেটআপ কোড:  $(sed -n 's/^SETUP_CODE=//p' .env)   (প্রথমবার কোম্পানি বানাতে লাগবে)"
