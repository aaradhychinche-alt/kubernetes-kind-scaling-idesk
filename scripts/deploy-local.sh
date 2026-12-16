#!/usr/bin/env bash
set -euo pipefail

if [[ ! -f .env ]]; then
  echo "Create .env from .env.example and set ODOO_DB_PASSWORD first." >&2
  exit 1
fi
password="$(sed -n 's/^ODOO_DB_PASSWORD=//p' .env)"
if [[ -z "$password" || "$password" == "replace-with-a-local-demo-password" ]]; then
  echo "Set a non-placeholder ODOO_DB_PASSWORD in .env first." >&2
  exit 1
fi

docker compose -f compose.postgres.yaml up -d --wait
db_host="$(docker inspect --format '{{(index .NetworkSettings.Networks "kind").IPAddress}}' scaling-demo-odoo-postgres)"
kubectl --context kind-scaling-demo apply -f k8s/namespaces.yaml
kubectl --context kind-scaling-demo create secret generic odoo-db -n odoo \
  --from-literal="host=$db_host" \
  --from-literal="password=$password" \
  --dry-run=client -o yaml | kubectl --context kind-scaling-demo apply -f -
kubectl --context kind-scaling-demo apply -k k8s
docker compose -f compose.gateway.yaml up -d

