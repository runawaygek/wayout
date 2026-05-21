#!/usr/bin/env bash
set -euo pipefail

DEFAULT_DOMAIN="oss-us-east-1.aliyuncs.com"
DOMAIN_SPECIFIED=0

if [[ -n "${ANYTLS_DOMAIN:-}" || -n "${DOMAIN:-}" ]]; then
  DOMAIN_SPECIFIED=1
fi

export ANYTLS_USER="${ANYTLS_USER:-${ANYTLS_USERNAME:-ninja}}"
export ANYTLS_PASSWORD="${ANYTLS_PASSWORD:-6ZyiMlhAZnVja2dmdw==}"
export ANYTLS_DOMAIN="${ANYTLS_DOMAIN:-${DOMAIN:-${DEFAULT_DOMAIN}}}"
KEY_PATH="/etc/sbox/key.pem"
CERT_PATH="/etc/sbox/cert.pem"

if [[ "${DOMAIN_SPECIFIED}" == "1" ]]; then
  /usr/local/bin/gencert.sh "${ANYTLS_DOMAIN}" "/etc/sbox" "${KEY_PATH}" "${CERT_PATH}"
elif [[ ! -s "${KEY_PATH}" || ! -s "${CERT_PATH}" ]]; then
  /usr/local/bin/gencert.sh "${ANYTLS_DOMAIN}" "/etc/sbox" "${KEY_PATH}" "${CERT_PATH}"
fi

envsubst '${ANYTLS_USER} ${ANYTLS_PASSWORD} ${ANYTLS_DOMAIN}' \
  < /etc/sbox/config.json.tpl \
  > /etc/sbox/config.json

cat > /etc/sbox/client.json <<EOF
{
  "name": "${ANYTLS_USER}",
  "password": "${ANYTLS_PASSWORD}",
  "idle_session_check_interval": "30s",
  "idle_session_timeout": "30s",
  "min_idle_session": 0,
  "server": "<server>",
  "server_port": <port>,
  "tag": "<tag>",
  "tcp_fast_open": false,
  "tls": {
    "alpn": [
      "h2"
    ],
    "enabled": true,
    "insecure": true,
    "server_name": "${ANYTLS_DOMAIN}",
    "utls": {
      "enabled": true,
      "fingerprint": "chrome"
    }
  },
  "type": "anytls"
}
EOF

echo "Generated sing-box client profile:"
cat /etc/sbox/client.json

exec sbox run -C /etc/sbox
