#!/usr/bin/env bash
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
