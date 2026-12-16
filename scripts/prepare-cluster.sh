#!/usr/bin/env bash
set -euo pipefail

kind create cluster --config kind-config.yaml
helm repo add traefik https://traefik.github.io/charts
helm repo update
helm upgrade --install traefik traefik/traefik \
  --namespace traefik --create-namespace \
  --values traefik-values.yaml

