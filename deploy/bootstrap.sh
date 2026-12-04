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

# Run only on the newly approved Amazon Linux 2023 demo instance, as root.
# Upload this directory and the built WAR first. No secrets in user data or arguments.
set -euo pipefail
umask 077
[[ $(id -u) == 0 ]] || { echo 'Run as root' >&2; exit 1; }
source_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
war_file=${1:?Usage: bootstrap.sh /absolute/path/jpetstore.war}
[[ -f "$war_file" ]] || exit 1
[[ ! -e /opt/jpetstore ]] || { echo 'Existing installation: use redeploy procedure' >&2; exit 1; }
dnf upgrade --security -y
dnf install -y java-21-amazon-corretto-headless nginx curl-minimal tar gzip python3
useradd --system --home-dir /var/lib/jpetstore --shell /sbin/nologin jpetstore
install -d -m 0755 /opt/jpetstore
ln -s "$(dirname "$(dirname "$(readlink -f /usr/bin/java)")")" /opt/jpetstore/java
install -d -o jpetstore -g jpetstore -m 0700 /var/lib/jpetstore/data /var/lib/jpetstore/backups
tomcat_version=9.0.120
archive="apache-tomcat-${tomcat_version}.tar.gz"
download_dir=$(mktemp -d)
cd "$download_dir"
base_url="https://archive.apache.org/dist/tomcat/tomcat-9/v${tomcat_version}/bin"
curl --fail --silent --show-error --location --proto '=https' --tlsv1.2 -O "$base_url/$archive"
curl --fail --silent --show-error --location --proto '=https' --tlsv1.2 -O "$base_url/$archive.sha512"
sha512sum --check "$archive.sha512"
tar --extract --gzip --file "$archive" --directory /opt/jpetstore
mv "/opt/jpetstore/apache-tomcat-${tomcat_version}" /opt/jpetstore/tomcat
# Remove bundled apps only inside this newly created installation.
python3 - <<'PY'
from pathlib import Path
import shutil
root = Path('/opt/jpetstore/tomcat/webapps').resolve()
for child in root.iterdir():
    if child.is_symlink() or child.is_file():
        child.unlink()
    elif child.is_dir():
        shutil.rmtree(child)
PY
cat > /opt/jpetstore/tomcat/conf/server.xml <<'XML'
<?xml version="1.0" encoding="UTF-8"?>
<Server port="-1">
  <Listener className="org.apache.catalina.core.JreMemoryLeakPreventionListener" />
  <Service name="Catalina">
    <Connector address="127.0.0.1" port="8080" protocol="HTTP/1.1"
               URIEncoding="UTF-8" connectionTimeout="20000" maxThreads="80"
               maxPostSize="1048576" server="JPetStore" />
    <Engine name="Catalina" defaultHost="localhost">
      <Host name="localhost" appBase="webapps" unpackWARs="true" autoDeploy="false">
        <Valve className="org.apache.catalina.valves.ErrorReportValve"
               showReport="false" showServerInfo="false" />
      </Host>
    </Engine>
  </Service>
</Server>
XML
install -m 0640 "$war_file" /opt/jpetstore/tomcat/webapps/ROOT.war
chown -R root:jpetstore /opt/jpetstore/tomcat
chmod -R g+rX,o-rwx /opt/jpetstore/tomcat
chown -R jpetstore:jpetstore /opt/jpetstore/tomcat/{logs,temp,work,webapps}
# Expand before enabling ProtectSystem=strict; Tomcat cannot modify webapps at runtime.
python3 - <<'PY'
from zipfile import ZipFile
with ZipFile('/opt/jpetstore/tomcat/webapps/ROOT.war') as war:
    war.extractall('/opt/jpetstore/tomcat/webapps/ROOT')
PY
chown -R root:jpetstore /opt/jpetstore/tomcat/webapps
chmod -R g+rX,o-rwx /opt/jpetstore/tomcat/webapps
install -m 0644 "$source_dir/jpetstore.service" /etc/systemd/system/jpetstore.service
if [[ ! -e /etc/jpetstore.env ]]; then
    printf 'JPETSTORE_AI_KEY=\n' > /etc/jpetstore.env
    chmod 0600 /etc/jpetstore.env
fi
# AL2023 nginx ships a default server in nginx.conf; provision only on a new instance.
cat > /etc/nginx/nginx.conf <<'NGINX'
user nginx;
worker_processes auto;
error_log /var/log/nginx/error.log warn;
pid /run/nginx.pid;
include /usr/share/nginx/modules/*.conf;
events { worker_connections 1024; }
http {
    include /etc/nginx/mime.types;
    default_type application/octet-stream;
    sendfile on;
    keepalive_timeout 65;
    include /etc/nginx/conf.d/*.conf;
}
NGINX
install -m 0644 "$source_dir/nginx.conf" /etc/nginx/conf.d/jpetstore.conf
nginx -t
systemctl daemon-reload
systemctl enable --now jpetstore nginx
echo 'Installed. AI key is still required. Keep web ingress closed pending security review.'
