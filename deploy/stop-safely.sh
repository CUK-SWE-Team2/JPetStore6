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

# Gracefully save HSQLDB before an explicitly approved EC2 stop. Does not stop EC2 itself.
set -euo pipefail
umask 077
[[ $(id -u) == 0 ]] || exit 1
systemctl stop jpetstore
[[ $(systemctl show jpetstore -p ActiveState --value) == inactive ]]
[[ $(systemctl show jpetstore -p Result --value) == success ]]
[[ $(systemctl show jpetstore -p MainPID --value) == 0 ]]
python3 - <<'PY'
from pathlib import Path
directory = Path('/var/lib/jpetstore/data')
properties = (directory / 'jpetstore.properties').read_text()
assert 'modified=no' in properties.splitlines(), 'HSQLDB did not finish clean shutdown'
assert not (directory / 'jpetstore.lck').exists(), 'Database lock still exists'
assert (directory / 'jpetstore.script').stat().st_size > 0, 'Database script missing'
print('HSQLDB clean shutdown verified: modified=no, no lock, persisted database script present')
PY
backup_dir="/var/lib/jpetstore/backups/pre-stop-$(date -u +%Y%m%dT%H%M%SZ)"
install -d -m 0700 "$backup_dir"
tar --create --gzip --file "$backup_dir/data.tar.gz" --directory /var/lib/jpetstore data
gzip --test "$backup_dir/data.tar.gz"
sync
echo "Database saved and filesystem synced; backup: $backup_dir/data.tar.gz"
systemctl show jpetstore -p ActiveState -p Result -p MainPID
