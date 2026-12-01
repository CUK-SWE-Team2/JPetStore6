#!/usr/bin/env bash
# nginx ExecStartPre: fail closed if the short-lived certificate needs recovery.
set -euo pipefail
minimum_seconds=${1:-86400}
[[ "$minimum_seconds" =~ ^[0-9]+$ ]] || exit 1
if [[ -f /etc/nginx/jpetstore.htpasswd ]] && \
   openssl x509 -checkend "$minimum_seconds" -noout -in /etc/letsencrypt/live/jpetstore-demo/fullchain.pem >/dev/null 2>&1; then
    install -m 0644 /etc/jpetstore/nginx-https.conf /etc/nginx/conf.d/jpetstore.conf
else
    install -m 0644 /etc/jpetstore/nginx-acme.conf /etc/nginx/conf.d/jpetstore.conf
fi
