#!/usr/bin/env bash
set -euo pipefail
umask 077
[[ $(id -u) == 0 ]] || exit 1
backup_dir="/var/lib/jpetstore/backups/verification-$(date -u +%Y%m%dT%H%M%SZ)"
install -d -m 0700 "$backup_dir"
systemctl stop jpetstore
tar --create --gzip --file "$backup_dir/data.tar.gz" --directory /var/lib/jpetstore data
systemctl start jpetstore
curl --fail --silent --show-error --retry 20 --retry-connrefused --retry-delay 2 http://127.0.0.1:8080/ > /dev/null
systemctl is-active jpetstore
echo "Graceful DB shutdown, stopped-file backup and application restart completed: $backup_dir"
