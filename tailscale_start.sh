#!/bin/sh
set -e

tailscaled --tun=userspace-networking --state=mem: --socks5-server=127.0.0.1:1055 &
sleep 3

# já sobe o socat; ele só usa o proxy quando chega uma conexão
socat -d -d TCP-LISTEN:3306,bind=127.0.0.1,fork,reuseaddr \
  SOCKS5-CONNECT:127.0.0.1:1055:100.117.221.66:3306 &

tailscale up --authkey="${TAILSCALE_AUTH_KEY}" --hostname=render-meu-site
echo "Tailscale está pronto."

wait