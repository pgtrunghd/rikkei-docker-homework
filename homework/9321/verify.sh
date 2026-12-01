#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
compose() { docker compose -p storex9321 "$@"; }
mkdir -p evidence
compose config --quiet
compose up -d --build --wait
compose exec -T nginx_proxy nginx -t > evidence/nginx-validation.txt 2>&1
python3 - <<'PY'
import json, os
from pathlib import Path
from urllib.request import urlopen, build_opener, HTTPRedirectHandler
from urllib.error import HTTPError
base='http://localhost:'+os.environ.get('PROXY_PORT','80')
class NoRedirect(HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        return None
opener=build_opener(NoRedirect)
results=[]
for prefix, service in [('users','user_service'), ('products','product_service')]:
    for suffix, path, query in [('/', '/', ''), ('/42?source=proxy', '/42', 'source=proxy'), ('?page=2', '/', 'page=2')]:
        target=base+'/'+prefix+suffix
        if suffix.startswith('?'):
            try:
                opener.open(target, timeout=5)
                raise AssertionError('Expected slash redirect')
            except HTTPError as error:
                assert error.code == 308,error.code
                target=error.headers['Location']
                assert target.endswith('/'+prefix+'/?page=2'),target
        with urlopen(target, timeout=5) as response:
            actual=json.load(response)
            assert response.status == 200
        assert actual == {'service':service,'path':path,'query':query},actual
        results.append({'request':'/'+prefix+suffix,'response':actual})
try:
    urlopen(base+'/unknown', timeout=5)
    raise AssertionError('Unknown route should return 404')
except HTTPError as error:
    assert error.code == 404,error.code
Path('evidence/routing-results.json').write_text(json.dumps(results, indent=2)+'\n')
print('PASS: both services receive the correct rewritten paths and query strings; unknown route returns 404.')
PY
for service in user_service product_service; do
  bindings="$(docker inspect --format '{{json .HostConfig.PortBindings}}' "$(compose ps -q "$service")")"
  test "$bindings" = '{}' || test "$bindings" = 'null'
done
compose ps > evidence/compose-ps.txt
compose logs --no-color | sed 's/[[:space:]]*$//' > evidence/services.log
printf 'PASS: nginx -t; /users/ and /products/ route correctly.\nPASS: path prefix stripped; query preserved; slash redirect verified.\nPASS: only proxy has a published host port.\n' | tee evidence/result.txt
