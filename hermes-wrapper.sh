#!/bin/sh
set -eu

if [ "$(id -u)" = "0" ]; then
  exec setpriv --reuid=1000 --regid=1000 --init-groups \
    env HOME=/home/hermes PATH="/home/hermes/.local/bin:${PATH}" \
    /home/hermes/.local/bin/hermes-real "$@"
fi

exec /home/hermes/.local/bin/hermes-real "$@"
