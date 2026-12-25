#!/bin/sh
set -e

tailscaled --tun=userspace-networking --socks5-server=localhost:1055 &
sleep 3

tailscale up --authkey="${TAILSCALE_AUTH_KEY}" --hostname=render-meu-site

for i in $(seq 1 30); do
  if tailscale status --json 2>/dev/null | grep -q '"BackendState":"Running"'; then
    echo "Tailscale está pronto."
    break
  fi
  sleep 2
done

# Encaminha 127.0.0.1:3306 do container -> MySQL no PC via tailnet
SOCKS5_ADDRESS=127.0.0.1 SOCKS5_PORT=1055 \
  socat TCP-LISTEN:3306,fork,reuseaddr SOCKS5:127.0.0.1:100.117.221.66:3306 &

wait