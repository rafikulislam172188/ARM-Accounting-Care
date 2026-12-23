#!/bin/sh
# নিজের কম্পিউটারে (Mac বা Linux) চালু করা
cd "$(dirname "$0")" || exit 1
[ -f .env ] || (umask 077; echo "POSTGRES_PASSWORD=$(od -An -N24 -tx1 /dev/urandom | tr -d ' \n')" > .env)
mkdir -p backups
docker compose up -d || exit 1
echo "http://localhost:3000"
