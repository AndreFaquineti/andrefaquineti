#!/bin/sh
set -e

# 1. Inicia o tailscaled em modo userspace com proxy SOCKS5
tailscaled --tun=userspace-networking --socks5-server=localhost:1055 &
sleep 3

# 2. Autentica o Tailscale
tailscale up --authkey="${TAILSCALE_AUTH_KEY}" --hostname=render-meu-site

# 3. Espera o Tailscale ficar "Running" (timeout de 60s)
for i in $(seq 1 30); do
  if tailscale status --json 2>/dev/null | grep -q '"BackendState":"Running"'; then
    echo "Tailscale está pronto."
    break
  fi
  sleep 2
done

# 4. Cria a ponte TCP local (3307) -> SOCKS5 -> MariaDB na tailnet
socat TCP-LISTEN:3307,fork,reuseaddr \
  SOCKS5-CONNECT:localhost:1055:100.117.221.66:3306 &

# 5. Mantém o contêiner vivo (o Apache roda em foreground no CMD)
wait