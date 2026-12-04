#!/usr/bin/env bash
#
#    Copyright 2010-2026 the original author or authors.
#
#    Licensed under the Apache License, Version 2.0 (the "License");
#    you may not use this file except in compliance with the License.
#    You may obtain a copy of the License at
#
#       https://www.apache.org/licenses/LICENSE-2.0
#
#    Unless required by applicable law or agreed to in writing, software
#    distributed under the License is distributed on an "AS IS" BASIS,
#    WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
#    See the License for the specific language governing permissions and
#    limitations under the License.
#

# Run after bootstrap, with TCP 80 open for ACME. Open 443 only after validation.
# Read the separate demo gate password from stdin; never pass it as an argument.
set -euo pipefail
umask 077
[[ $(id -u) == 0 ]] || exit 1
public_ip=${1:?Usage: configure-https.sh PUBLIC_IPV4 < protected-password-file}
python3 - "$public_ip" <<'PY'
import ipaddress
import sys
address = ipaddress.ip_address(sys.argv[1])
assert address.version == 4 and address.is_global, 'Expected a public IPv4 address'
PY
IFS= read -r gate_password
[[ ${#gate_password} -ge 20 ]] || { echo 'Gate password must contain at least 20 characters' >&2; exit 1; }
source_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
dnf install -y python3.11 python3.11-pip httpd-tools
python3.11 -m venv /opt/jpetstore/certbot
/opt/jpetstore/certbot/bin/pip install 'certbot>=5.4,<6'
printf '%s\n' "$gate_password" | htpasswd -ciB -C 12 /etc/nginx/jpetstore.htpasswd demo > /dev/null 2>&1
unset gate_password
chown root:nginx /etc/nginx/jpetstore.htpasswd
chmod 0640 /etc/nginx/jpetstore.htpasswd
install -d -m 0755 /var/www/letsencrypt
# First check challenge reachability using a staging certificate in separate directories.
common_args=(certonly --non-interactive --agree-tos --register-unsafely-without-email
    --preferred-profile shortlived --webroot --webroot-path /var/www/letsencrypt
    --ip-address "$public_ip" --cert-name jpetstore-demo)
/opt/jpetstore/certbot/bin/certbot "${common_args[@]}" --staging \
    --config-dir /etc/letsencrypt-staging --work-dir /var/lib/letsencrypt-staging \
    --logs-dir /var/log/letsencrypt-staging
/opt/jpetstore/certbot/bin/certbot "${common_args[@]}"
install -d -m 0755 /etc/jpetstore
install -m 0644 "$source_dir/nginx.conf" /etc/jpetstore/nginx-acme.conf
sed "s/__PUBLIC_IP__/$public_ip/g" "$source_dir/nginx-https.conf.template" > /etc/jpetstore/nginx-https.conf
install -m 0644 /etc/jpetstore/nginx-https.conf /etc/nginx/conf.d/jpetstore.conf
nginx -t
# Only loopback nginx can reach this connector; public HTTPS remains authoritative.
python3 - <<'PY'
from pathlib import Path
import xml.etree.ElementTree as ET
server = Path('/opt/jpetstore/tomcat/conf/server.xml')
tree = ET.parse(server)
connector = tree.find('./Service/Connector')
connector.set('scheme', 'https')
connector.set('secure', 'true')
connector.set('proxyPort', '443')
tree.write(server, encoding='UTF-8', xml_declaration=True)
Path('/opt/jpetstore/tomcat/conf/context.xml').write_text(
    '<Context useHttpOnly="true"><CookieProcessor sameSiteCookies="lax" /></Context>\n', encoding='UTF-8')
PY
systemctl restart jpetstore
systemctl reload nginx
install -d -m 0755 /etc/letsencrypt/renewal-hooks/deploy
install -m 0750 "$source_dir/restore-https.sh" /usr/local/sbin/jpetstore-restore-https
install -m 0750 "$source_dir/select-https-config.sh" /usr/local/sbin/jpetstore-select-https-config
printf '#!/bin/sh\nexec /usr/local/sbin/jpetstore-restore-https\n' > /etc/letsencrypt/renewal-hooks/deploy/reload-nginx.sh
chmod 0750 /etc/letsencrypt/renewal-hooks/deploy/reload-nginx.sh
install -d -m 0755 /etc/systemd/system/nginx.service.d
cat > /etc/systemd/system/nginx.service.d/jpetstore-https-guard.conf <<'UNIT'
[Service]
ExecStartPre=/usr/local/sbin/jpetstore-select-https-config
UNIT
cat > /etc/systemd/system/jpetstore-certbot.service <<'UNIT'
[Unit]
Description=Renew JPetStore short lived IP certificate
Wants=network-online.target
After=network-online.target nginx.service
[Service]
Type=oneshot
ExecStart=/opt/jpetstore/certbot/bin/certbot renew --quiet --no-random-sleep-on-renew
ExecStartPost=/usr/local/sbin/jpetstore-restore-https
UNIT
cat > /etc/systemd/system/jpetstore-certbot.timer <<'UNIT'
[Unit]
Description=Check JPetStore certificate renewal twice daily
[Timer]
OnCalendar=*-*-* 00,12:00:00
RandomizedDelaySec=30s
OnBootSec=30s
Persistent=true
[Install]
WantedBy=timers.target
UNIT
systemctl daemon-reload
systemctl enable --now jpetstore-certbot.timer
/opt/jpetstore/certbot/bin/certbot renew --dry-run --run-deploy-hooks --no-random-sleep-on-renew
echo 'HTTPS configured. Validate TLS externally and confirm unauthenticated access is blocked.'
