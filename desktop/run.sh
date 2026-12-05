#!/usr/bin/env bash
# Start the desktop dashboard. Prompts for the Pi IP, saves it as the default in
# docker-compose.yml (so a plain `docker compose up` uses it too), then runs docker compose.
# Stop: docker compose down   (wipe data too: docker compose down -v)
set -euo pipefail
cd "$(dirname "$0")"

# Current default target, read from docker-compose.yml.
CURRENT=$(sed -nE 's/.*PI_TARGETS: \$\{PI_TARGETS:-([^}]*)\}.*/\1/p' docker-compose.yml)

read -rp "Pi IP [${CURRENT%:50051}]: " PI_IP
PI_IP="${PI_IP:-$CURRENT}"
[[ "$PI_IP" == *:* ]] || PI_IP="$PI_IP:50051"

# Write the new target into docker-compose.yml (default value and usage comment).
if [[ "$PI_IP" != "$CURRENT" ]]; then
  perl -pi -e "s/\Q$CURRENT\E/$PI_IP/g" docker-compose.yml
  echo "docker-compose.yml: PI_TARGETS default $CURRENT -> $PI_IP"
fi
export PI_TARGETS="$PI_IP"

mkdir -p images
docker compose up -d --build --remove-orphans

echo "Grafana:    http://localhost:3000  (admin/admin)"
echo "Prometheus: http://localhost:9090/targets"
echo "Images:     http://localhost:9110/images/"
