# Sigilbox bridge relay

A blind pipe for the Sigilbox browser bridge. The relay sees ciphertext,
message sizes, timing and room ids. It never sees plaintext and it cannot
pair with your app, because pairing keys never pass through it in the clear.

## Run

```sh
npm install
npm start
```

Listens on port 8788. `/healthz` answers with counts only.

## Room behavior

Rooms live at `/r/<32 hex>`. The first socket to a room waits, the second
connects the pipe, a third is rejected with 409. Messages over 64 KiB are
dropped and the sender is disconnected. When either side leaves, the whole
room closes, because a half-open pipe is useless once the end to end
handshake has completed. Clients that want to keep a session alive reconnect
with backoff and open a fresh room, so expect short-lived rooms rather than
permanent ones. A room that idles for `IDLE_MS` (90 seconds by default) is
closed.

## What to know before exposing it

Put it behind a TLS terminator. Caddy example:

```caddyfile
relay.example.com {
  reverse_proxy 127.0.0.1:8788
}
```

nginx example:

```nginx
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

Settings come from environment variables:

| Variable | Default | Meaning |
|---|---|---|
| `PORT` | `8788` | Listen port |
| `HOST` | `0.0.0.0` | Listen address |
| `IDLE_MS` | `90000` | Close a room after this many idle milliseconds |
| `MAX_ROOMS` | `10000` | Open rooms allowed at once |
| `MAX_PER_IP` | `20` | Simultaneous connections per address |
| `CONNECTS_PER_MIN` | `60` | New connections per address per minute |
| `TRUST_PROXY` | off | Set to `1` to read the client address from `X-Forwarded-For` |
| `LOG_IPS` | off | Set to `1` to put addresses in the access log |

Access logs contain counts and truncated room ids only, unless `LOG_IPS=1`.

## Docker

```sh
docker compose up --build
```
