#!/bin/sh
set -eu

mkdir -p /home/hermes/.hermes
chown -R hermes:hermes /home/hermes/.hermes

if [ -S /var/run/docker.sock ]; then
  docker_gid="$(stat -c '%g' /var/run/docker.sock)"
  docker_group="$(getent group "$docker_gid" | cut -d: -f1 || true)"

  if [ -z "$docker_group" ]; then
    docker_group="dockerhost"
    groupadd -g "$docker_gid" "$docker_group" 2>/dev/null || true
  fi

  usermod -aG "$docker_group" hermes 2>/dev/null || true
fi

exec setpriv --reuid=1000 --regid=1000 --init-groups \
  env HOME=/home/hermes PATH="/home/hermes/.local/bin:${PATH}" "$@"
