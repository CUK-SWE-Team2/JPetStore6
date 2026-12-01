#!/usr/bin/env bash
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
