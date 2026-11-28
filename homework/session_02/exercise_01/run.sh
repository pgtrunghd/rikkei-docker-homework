#!/usr/bin/env bash
set -euo pipefail
if docker container inspect quickbite-db >/dev/null 2>&1; then
  docker start quickbite-db
else
  docker run -d --name quickbite-db -p 5432:5432 \
    -e POSTGRES_PASSWORD=12345678 postgres:15-alpine
fi
docker ps --filter name=^/quickbite-db$
docker images postgres:15-alpine
docker exec quickbite-db sh -c 'until pg_isready -U postgres; do sleep 1; done'
