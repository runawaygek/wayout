# sbox anytls server image

This image packages the official binary as `sbox` on Ubuntu and starts an anytls
server.

## Environment variables

| Variable | Default | Description |
| --- | --- | --- |
| `ANYTLS_USER` | `ninja` | anytls username. `ANYTLS_USERNAME` is also accepted. |
| `ANYTLS_PASSWORD` | `6ZyiMlhAZnVja2dmdw==` | anytls password. |
| `ANYTLS_DOMAIN` | `oss-us-east-1.aliyuncs.com` | TLS server name. If set, a self-signed certificate is generated at startup. |

If no domain is specified, the image uses the default config values and the
default certificate generated during image build.

At startup the container also writes `/etc/sbox/client.json` and prints a
template client profile to stdout with placeholders for the client-only fields.

## Run

```bash
docker run --rm -p 443:443 \
  -e ANYTLS_USER=ninja \
  -e ANYTLS_PASSWORD='your-password' \
  -e ANYTLS_DOMAIN=example.com \
  ghcr.io/OWNER/REPO:latest
```

The GitHub Actions workflow builds and pushes `linux/amd64` and `linux/arm64`
images to GHCR.
