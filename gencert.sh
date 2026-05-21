#!/usr/bin/env bash
set -euo pipefail

DOMAIN="${1:-${ANYTLS_DOMAIN:-oss-us-east-1.aliyuncs.com}}"
OUT_DIR="${2:-${CERT_DIR:-/etc/sbox}}"
KEY_FILE="${3:-${ANYTLS_KEY_PATH:-${OUT_DIR}/key.pem}}"
CERT_FILE="${4:-${ANYTLS_CERT_PATH:-${OUT_DIR}/cert.pem}}"

mkdir -p "${OUT_DIR}"

# 生成 PEM 格式的证书与私钥
openssl req -x509 \
  -newkey rsa:2048 \
  -sha256 \
  -days 3650 \
  -nodes \
  -keyout "${KEY_FILE}" \
  -out "${CERT_FILE}" \
  -subj "/CN=${DOMAIN}" \
  -addext "subjectAltName=DNS:${DOMAIN},DNS:*.${DOMAIN}"

# 限制私钥权限
chmod 600 "${KEY_FILE}"

# 验证输出的证书是否包含正确的 SAN 扩展
openssl x509 -in "${CERT_FILE}" -text -noout | grep -A 2 "Subject Alternative Name"

echo -e "\nSuccess: Created ${CERT_FILE} and ${KEY_FILE}"
