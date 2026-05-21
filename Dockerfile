FROM ubuntu:24.04

ARG TARGETARCH
ARG SING_BOX_VERSION=1.13.12

RUN apt-get update \
  && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    gettext-base \
    openssl \
    tar \
  && rm -rf /var/lib/apt/lists/*

RUN set -eux; \
  case "${TARGETARCH}" in \
    amd64|arm64) arch="${TARGETARCH}" ;; \
    *) echo "Unsupported TARGETARCH: ${TARGETARCH}" >&2; exit 1 ;; \
  esac; \
  curl -fsSL "https://github.com/SagerNet/sing-box/releases/download/v${SING_BOX_VERSION}/sing-box-${SING_BOX_VERSION}-linux-${arch}.tar.gz" -o /tmp/sbox.tar.gz; \
  mkdir -p /tmp/sbox-bin; \
  tar -xzf /tmp/sbox.tar.gz --strip-components=1 -C /tmp/sbox-bin; \
  bin="$(find /tmp/sbox-bin -maxdepth 1 -type f -perm /111 | head -n 1)"; \
  install -m 0755 "${bin}" /usr/local/bin/sbox; \
  rm -rf /tmp/sbox.tar.gz /tmp/sbox-bin

COPY config.json.tpl /etc/sbox/config.json.tpl
COPY gencert.sh /usr/local/bin/gencert.sh
COPY entrypoint.sh /usr/local/bin/entrypoint.sh

RUN chmod +x /usr/local/bin/gencert.sh /usr/local/bin/entrypoint.sh \
  && /usr/local/bin/gencert.sh oss-us-east-1.aliyuncs.com /etc/sbox /etc/sbox/key.pem /etc/sbox/cert.pem

EXPOSE 443/tcp

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
