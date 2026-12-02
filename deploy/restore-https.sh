#!/usr/bin/env bash
# Run after a successful renewal and at boot after nginx serves ACME HTTP.
set -euo pipefail
openssl x509 -checkend 86400 -noout -in /etc/letsencrypt/live/jpetstore-demo/fullchain.pem > /dev/null
install -m 0644 /etc/jpetstore/nginx-https.conf /etc/nginx/conf.d/jpetstore.conf
nginx -t
systemctl reload nginx
