#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
compose() { docker compose -p storex9320 "$@"; }
mkdir -p evidence
compose config --quiet
compose up -d --build --wait
for attempt in {1..30}; do
  if curl --fail --silent http://localhost:18082/db-check > evidence/db-check.txt; then break; fi
  sleep 1
done
test "$(cat evidence/db-check.txt)" = 'Database connection successful: storex_db'
postgres_id="$(compose ps -q postgres)"
backend_id="$(compose ps -q backend)"
docker inspect --format '{{json .HostConfig.PortBindings}}' "$postgres_id" > evidence/postgres-port-bindings.json
docker inspect --format '{{json .NetworkSettings.Networks}}' "$postgres_id" > /tmp/storex9320-postgres-networks.json
docker inspect --format '{{json .NetworkSettings.Networks}}' "$backend_id" > /tmp/storex9320-backend-networks.json
python3 - <<'PY'
import json
from pathlib import Path
bindings=json.loads(Path('evidence/postgres-port-bindings.json').read_text())
assert not bindings, bindings
for service in ('postgres', 'backend'):
    networks=json.loads(Path('/tmp/storex9320-'+service+'-networks.json').read_text())
    assert set(networks) == {'storex-net'}, (service, networks.keys())
Path('evidence/networks.txt').write_text('postgres: storex-net\nbackend: storex-net\n')
PY
git check-ignore .env > evidence/git-ignore.txt
test -z "$(git ls-files -- .env)"
compose ps > evidence/compose-ps.txt
compose logs --no-color backend | sed 's/[[:space:]]*$//' > evidence/backend.log
printf 'PASS: backend connects to PostgreSQL on storex-net.\nPASS: PostgreSQL has no published host ports.\nPASS: both services use only storex-net.\nPASS: .env ignored and not tracked by Git.\n' | tee evidence/result.txt
