#!/usr/bin/env bash
set -euo pipefail

if [[ ! -d odoo/addons/hospital ]]; then
  echo "Odoo add-ons missing. See the private source checkout steps in README.md" >&2
  exit 1
fi
if [[ ! -f apps/patient-embrace/package.json ]]; then
  echo "Patient Embrace source missing. See the private source checkout steps in README.md" >&2
  exit 1
fi

docker build -t scaling-demo/odoo:17.0 -f odoo/Dockerfile odoo/
docker build -t scaling-demo/patient-embrace:demo -f patient-embrace/Dockerfile .
kind load docker-image scaling-demo/odoo:17.0 --name scaling-demo
kind load docker-image scaling-demo/patient-embrace:demo --name scaling-demo

