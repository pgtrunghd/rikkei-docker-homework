#!/usr/bin/env python3
"""Verify the running Compose stack and save real evidence."""
import json
from pathlib import Path
import subprocess
from urllib.request import urlopen

root = Path(__file__).resolve().parents[3]
out = Path(__file__).resolve().parent

def run(*args):
    return subprocess.check_output(args, cwd=root, text=True)

run("docker", "compose", "config", "--quiet")
rows = [json.loads(line) for line in run("docker", "compose", "ps", "--format", "json").splitlines() if line.strip()]
expected = {"quickbite-" + name for name in ("user", "restaurant", "order", "notification")}
assert {row["Service"] for row in rows} == expected, rows
assert all(row["State"] == "running" and row["Health"] == "healthy" for row in rows), rows
network = json.loads(run("docker", "network", "inspect", "quickbite-net"))
network_names = {c["Name"] for c in network[0]["Containers"].values()}
assert "quickbite-db" in network_names
assert all(row["Name"] in network_names for row in rows)
results = []
for port, name in enumerate(("user", "restaurant", "order", "notification"), 8081):
    url = f"http://127.0.0.1:{port}/health/database"
    with urlopen(url, timeout=15) as response:
        data = json.load(response)
    assert data == {"service": f"{name}-service", "database": "postgres", "result": 1}, data
    results.append(f"PASS {url} -> {json.dumps(data)}")
(out / "compose-ps.txt").write_text("$ docker compose ps\n" + run("docker", "compose", "ps"))
(out / "network-inspect.json").write_text(json.dumps(network, indent=2) + "\n")
(out / "verification.txt").write_text("PASS: 4 running, healthy backend containers; external quickbite-net includes database and all backends.\n" + "\n".join(results) + "\n")
print("\n".join(results))
