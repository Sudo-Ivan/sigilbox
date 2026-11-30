# Sigilbox bridge relay

A blind pipe for the Sigilbox browser bridge. The relay sees ciphertext,
message sizes, timing and room ids. It never sees plaintext and it cannot
pair with your app, because pairing keys never pass through it in the clear.

## Run

```
npm install
npm start
```

Listens on port 8788. `/healthz` answers with counts only.

## What to know before exposing it

Put it behind a TLS terminator. Caddy example:

```
relay.example.com {
  reverse_proxy 127.0.0.1:8788
}
```

nginx example:

```
server {
  listen 443 ssl;
  server_name relay.example.com;
  location / {
    proxy_pass http://127.0.0.1:8788;
    proxy_http_version 1.1;
    proxy_set_header Upgrade $http_upgrade;
    proxy_set_header Connection "upgrade";
    proxy_read_timeout 120s;
  }
}
```

If you run it behind a proxy and want per-IP limits to see real addresses,
set `TRUST_PROXY=1` and make sure the proxy sets `X-Forwarded-For`.

Environment: `PORT`, `HOST`, `IDLE_MS`, `MAX_ROOMS`, `MAX_PER_IP`,
`CONNECTS_PER_MIN`, `TRUST_PROXY`, `LOG_IPS`. Access logs contain counts and
truncated room ids only, unless `LOG_IPS=1`.

## Docker

```
docker compose up --build
```
