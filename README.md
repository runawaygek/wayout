# sbox anytls server image

This image packages the official binary as `sbox` on Ubuntu and starts an anytls
server.

## Environment variables

| Variable | Default | Description |
| --- | --- | --- |
| `ANYTLS_USER` | `ninja` | anytls username. `ANYTLS_USERNAME` is also accepted. |
| `ANYTLS_PASSWORD` | `6ZyiMlhAZnVja2dmdw==` | anytls password. |
| `ANYTLS_DOMAIN` | `oss-us-east-1.aliyuncs.com` | TLS server name. If set, a self-signed certificate is generated at startup. |
| `ANYTLS_CLIENT_SERVER` | same as `ANYTLS_DOMAIN` | Server address used in the generated client profile. |
| `ANYTLS_CLIENT_SERVER_PORT` | `443` | Server port used in the generated client profile. |
| `ANYTLS_CLIENT_TAG` | `ANYTLS` | `detour` name in the generated client profile. |

If no domain is specified, the image uses the default config values and the
default certificate generated during image build.

At startup the container also writes `/etc/sbox/client.json` and prints the
client profile to stdout.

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
