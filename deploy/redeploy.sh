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

# Upload a new WAR over SSH, then run as root. Never copy a live HSQLDB database.
set -euo pipefail
umask 077
[[ $(id -u) == 0 ]] || exit 1
new_war=${1:?Usage: redeploy.sh /absolute/path/jpetstore.war}
[[ -f "$new_war" ]] || exit 1
python3 - "$new_war" <<'PY'
import sys
from zipfile import ZipFile
with ZipFile(sys.argv[1]) as war:
    assert 'WEB-INF/web.xml' in war.namelist(), 'Not a JPetStore WAR'
    assert war.testzip() is None, 'Corrupt WAR'
PY
stamp=$(date -u +%Y%m%dT%H%M%SZ)
backup_dir="/var/lib/jpetstore/backups/$stamp"
install -d -m 0700 "$backup_dir"
systemctl stop jpetstore
cp -a /var/lib/jpetstore/data "$backup_dir/data"
cp -a /opt/jpetstore/tomcat/webapps/ROOT.war "$backup_dir/ROOT.war"
install -m 0640 -o root -g jpetstore "$new_war" /opt/jpetstore/tomcat/webapps/ROOT.war
python3 - <<'PY'
from pathlib import Path
from zipfile import ZipFile
import shutil
target = Path('/opt/jpetstore/tomcat/webapps/ROOT')
assert target.resolve() == Path('/opt/jpetstore/tomcat/webapps/ROOT')
if target.exists():
    shutil.rmtree(target)
with ZipFile('/opt/jpetstore/tomcat/webapps/ROOT.war') as war:
    war.extractall(target)
PY
chown -R root:jpetstore /opt/jpetstore/tomcat/webapps
chmod -R g+rX,o-rwx /opt/jpetstore/tomcat/webapps
systemctl start jpetstore
curl --fail --silent --show-error --retry 15 --retry-connrefused --retry-delay 2 http://127.0.0.1:8080/ > /dev/null
printf 'Redeployed. Stopped database and previous WAR backup: %s\n' "$backup_dir"
