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

# O ncat vai escutar na porta 3306 local e encaminhar conexões
# através do proxy SOCKS5 do Tailscale (127.0.0.1:1055) para o MySQL (100.117.221.66:3306)
ncat --proxy-type socks5 --proxy 127.0.0.1:1055 --sh-exec "ncat 100.117.221.66 3306" -l 3306 --keep-open &

wait