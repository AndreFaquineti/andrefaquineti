#!/bin/sh
set -e

tailscaled --tun=userspace-networking &
sleep 3

tailscale up --authkey="${TAILSCALE_AUTH_KEY}" --hostname=render-meu-site

# O loop de espera é uma boa prática, mantenha-o
for i in $(seq 1 30); do
  if tailscale status --json 2>/dev/null | grep -q '"BackendState":"Running"'; then
    echo "Tailscale está pronto."
    break
  fi
  sleep 2
done

# O socat vai escutar na porta 3306 local e encaminhar conexões
# através do proxy SOCKS5 do Tailscale (127.0.0.1:1055) para o MySQL (100.117.221.66:3306)
socat TCP-LISTEN:3306,fork,reuseaddr SOCKS5-CONNECT:127.0.0.1:1055:100.117.221.66:3306 &

wait

