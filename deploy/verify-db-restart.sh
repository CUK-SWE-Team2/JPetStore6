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
backup_dir="/var/lib/jpetstore/backups/verification-$(date -u +%Y%m%dT%H%M%SZ)"
install -d -m 0700 "$backup_dir"
systemctl stop jpetstore
tar --create --gzip --file "$backup_dir/data.tar.gz" --directory /var/lib/jpetstore data
systemctl start jpetstore
curl --fail --silent --show-error --retry 20 --retry-connrefused --retry-delay 2 http://127.0.0.1:8080/ > /dev/null
systemctl is-active jpetstore
echo "Graceful DB shutdown, stopped-file backup and application restart completed: $backup_dir"
