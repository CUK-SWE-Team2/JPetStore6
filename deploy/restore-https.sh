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

# Run after a successful renewal and at boot after nginx serves ACME HTTP.
set -euo pipefail
openssl x509 -checkend 86400 -noout -in /etc/letsencrypt/live/jpetstore-demo/fullchain.pem > /dev/null
install -m 0644 /etc/jpetstore/nginx-https.conf /etc/nginx/conf.d/jpetstore.conf
nginx -t
systemctl reload nginx
