FROM gcr.io/alloydb-connectors/alloydb-auth-proxy:1.17.2 AS alloydb-proxy
FROM node:22-bookworm-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1

RUN apt-get update \
    && apt-get install -y --no-install-recommends python3 python3-venv ca-certificates \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY package.json package-lock.json ./
COPY services/api/package.json ./services/api/package.json
COPY apps/admin/package.json ./apps/admin/package.json
RUN npm ci

COPY services/api ./services/api
COPY services/agents/pyproject.toml ./services/agents/pyproject.toml
COPY services/agents/anuvach_agents ./services/agents/anuvach_agents
COPY services/agents/workbench ./services/agents/workbench
COPY services/agents/security_desk ./services/agents/security_desk
# Policy files the server loads into the knowledge base on start (see the entrypoint).
COPY docs/Grounding_Sources ./docs/Grounding_Sources
COPY services/scripts/import_grounding.py ./services/scripts/import_grounding.py

RUN npm run build --workspace services/api \
    && python3 -m venv /opt/venv \
    && /opt/venv/bin/pip install './services/agents[rag]' 'google-cloud-firestore>=2.19,<3'

COPY --from=alloydb-proxy /alloydb-auth-proxy /usr/local/bin/alloydb-auth-proxy
COPY services/cloudrun-entrypoint.sh /usr/local/bin/cloudrun-entrypoint
RUN chmod 755 /usr/local/bin/cloudrun-entrypoint

EXPOSE 8080
CMD ["/usr/local/bin/cloudrun-entrypoint"]
