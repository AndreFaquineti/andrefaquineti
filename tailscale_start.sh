#!/bin/sh
set -e

# Inicia o tailscaled em modo userspace (SEM proxy SOCKS5, pois usaremos o serve)
tailscaled --tun=userspace-networking &
sleep 3

# Autentica o Tailscale
tailscale up --authkey="${TAILSCALE_AUTH_KEY}" --hostname=render-meu-site

# Espera o Tailscale ficar "Running" (com timeout de 60s para evitar loop infinito)
for i in $(seq 1 30); do
  if tailscale status --json 2>/dev/null | grep -q '"BackendState":"Running"'; then
    echo "Tailscale está pronto."
    break
  fi
  sleep 2
done

# Expõe a porta 3307 local, encaminhando para o MariaDB na tailnet (100.117.221.66:3306)
tailscale serve --tcp=3307 tcp://100.117.221.66:3306 &

# Mantém o container vivo (o Apache roda em foreground no CMD)
wait