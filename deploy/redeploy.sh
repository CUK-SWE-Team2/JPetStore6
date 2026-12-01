#!/usr/bin/env bash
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
