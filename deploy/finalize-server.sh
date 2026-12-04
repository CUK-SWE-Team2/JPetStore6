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

set -euo pipefail
umask 077
[[ $(id -u) == 0 ]] || exit 1
source_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
install -m 0750 "$source_dir/select-https-config.sh" /usr/local/sbin/jpetstore-select-https-config
python3 - <<'PY'
from pathlib import Path
unit = Path('/etc/systemd/system/jpetstore-certbot.service')
text = unit.read_text()
text = text.replace('certbot renew --quiet\n', 'certbot renew --quiet --no-random-sleep-on-renew\n')
unit.write_text(text)
PY
systemctl daemon-reload
# Remove the one-time gate password upload. Its bcrypt hash remains in nginx.
rm -f -- /home/ec2-user/jpetstore-deploy/gate-password
systemd-analyze verify /etc/systemd/system/jpetstore.service /etc/systemd/system/jpetstore-certbot.service /etc/systemd/system/jpetstore-certbot.timer
systemctl is-enabled jpetstore nginx jpetstore-certbot.timer
systemctl is-active jpetstore nginx
stat -c '%a %U %G %n' /etc/jpetstore.env /etc/nginx/jpetstore.htpasswd
ss -lntp
df -h /
free -m
