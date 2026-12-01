#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
compose() { docker compose -p storex9319 "$@"; }
mkdir -p evidence
compose up -d --build --wait
for attempt in {1..30}; do
  if curl --fail --silent http://localhost:18081/dependencies-check > evidence/dependencies-before.json; then break; fi
  sleep 1
done
python3 -c 'import json; d=json.load(open("evidence/dependencies-before.json")); assert d == {"database":"storex_db","redis":"PONG"},d'
compose ps > evidence/compose-before.txt
compose logs --no-color backend > evidence/backend-before.log
compose ps -q postgres > evidence/postgres-container-before.txt
compose exec -T postgres psql -U admin -d storex_db -v ON_ERROR_STOP=1 <<'SQL'
CREATE TABLE IF NOT EXISTS persistence_probe (id INTEGER PRIMARY KEY, note TEXT NOT NULL);
INSERT INTO persistence_probe VALUES (9319, 'Data survives compose down/up') ON CONFLICT (id) DO NOTHING;
SQL
compose exec -T postgres psql -U admin -d storex_db -Atc 'SELECT id, note FROM persistence_probe WHERE id = 9319' > evidence/data-before.txt
compose down
compose up -d --wait
compose ps -q postgres > evidence/postgres-container-after.txt
compose ps > evidence/compose-after.txt
compose exec -T postgres psql -U admin -d storex_db -Atc 'SELECT id, note FROM persistence_probe WHERE id = 9319' > evidence/data-after.txt
cmp evidence/data-before.txt evidence/data-after.txt
test "$(cat evidence/data-after.txt)" = '9319|Data survives compose down/up'
test "$(cat evidence/postgres-container-before.txt)" != "$(cat evidence/postgres-container-after.txt)"
for attempt in {1..30}; do
  if curl --fail --silent http://localhost:18081/dependencies-check > evidence/dependencies-after.json; then break; fi
  sleep 1
done
python3 -c 'import json; d=json.load(open("evidence/dependencies-after.json")); assert d == {"database":"storex_db","redis":"PONG"},d'
compose logs --no-color backend > evidence/backend-after.log
printf 'PASS: PostgreSQL and Redis ready; backend connects to both.\nPASS: PostgreSQL container recreated; database row preserved after down/up.\n' | tee evidence/result.txt
