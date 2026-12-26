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

wait