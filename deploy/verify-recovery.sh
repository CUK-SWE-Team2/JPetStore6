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

# Simulate a certificate failing the validity window without changing time or certificate files.
set -euo pipefail
[[ $(id -u) == 0 ]] || exit 1
trap '/usr/local/sbin/jpetstore-restore-https' EXIT
/usr/local/sbin/jpetstore-select-https-config 864000000
nginx -t
systemctl reload nginx
python3 - <<'PY'
from urllib.request import urlopen
from urllib.error import HTTPError
import time
for attempt in range(40):
    try:
        urlopen('http://127.0.0.1/account/new', timeout=3)
        raise AssertionError('Application unexpectedly exposed')
    except HTTPError as error:
        if error.code == 503:
            assert b'<form' not in error.read()
            print('PASS: certificate recovery mode blocks signup with HTTP 503')
            break
        assert error.code in (308, 401), 'Unexpected recovery response'
        time.sleep(0.25)
else:
    raise AssertionError('nginx did not finish switching to ACME-only mode')
PY
systemctl start jpetstore-certbot.service
curl --silent --show-error --head --resolve 32.236.90.31:443:127.0.0.1 https://32.236.90.31/account
systemctl show jpetstore-certbot.service -p Result -p ExecMainStatus
echo 'PASS: renewal service restored the trusted HTTPS listener'
trap - EXIT
