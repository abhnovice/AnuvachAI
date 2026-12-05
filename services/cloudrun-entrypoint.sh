#!/bin/bash
set -u

cd /app/services/agents

cleanup() {
  kill -TERM ${agents_pid:+"$agents_pid"} ${api_pid:+"$api_pid"} ${proxy_pid:+"$proxy_pid"} 2>/dev/null || true
}
trap cleanup EXIT
trap 'exit 143' TERM
trap 'exit 130' INT

rag_enabled=${RAG_ENABLED:-false}
if [[ "${rag_enabled,,}" == true && -n "${ALLOYDB_INSTANCE_URI:-}" ]]; then
  alloydb-auth-proxy --public-ip --address 127.0.0.1 --port "${ALLOYDB_PORT:-5432}" \
    "$ALLOYDB_INSTANCE_URI" &
  proxy_pid=$!
fi

/opt/venv/bin/python -m anuvach_agents.serve &
agents_pid=$!

# Wait for both private listeners before Cloud Run can route public requests.
/opt/venv/bin/python - <<'PY' || exit 1
import os
import time
from urllib.error import URLError
from urllib.request import urlopen

bridge = os.getenv("WORKBENCH_PORT", "8000")
triage = os.getenv("A2A_PORT", "8011")
urls = (
    f"http://127.0.0.1:{bridge}/openapi.json",
    f"http://127.0.0.1:{triage}/.well-known/agent-card.json",
)
deadline = time.monotonic() + 60
for url in urls:
    while True:
        try:
            with urlopen(url, timeout=1):
                break
        except (URLError, TimeoutError):
            if time.monotonic() >= deadline:
                raise SystemExit(f"Private agent listener failed to start: {url}")
            time.sleep(0.25)
PY

node /app/services/api/dist/src/server.js &
api_pid=$!

# Keep the knowledge base in step with docs/Grounding_Sources: add files that are not
# in the database yet, then embed passages that have no embedding. Documents already
# there, including ones switched off in the console, are left alone. Set
# KNOWLEDGE_SYNC=false to skip.
if [[ "${rag_enabled,,}" == true && -n "${ALLOYDB_INSTANCE_URI:-}" \
      && "${KNOWLEDGE_SYNC:-true}" != false ]]; then
  (
    for attempt in 1 2 3 4 5 6; do
      if nice -n 10 /opt/venv/bin/python /app/services/scripts/import_grounding.py --new-only \
          && nice -n 10 /opt/venv/bin/python -m anuvach_agents.policy_embeddings; then
        echo "Knowledge base is current."
        break
      fi
      sleep 120
    done
  ) </dev/null 2>&1 | sed -u 's/^/[knowledge-sync] /' &
fi

wait -n "$api_pid" "$agents_pid"
status=$?
exit "$status"
