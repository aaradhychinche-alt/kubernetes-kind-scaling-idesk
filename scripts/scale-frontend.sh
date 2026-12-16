#!/usr/bin/env bash
set -euo pipefail

kubectl --context kind-scaling-demo scale deployment/patient-embrace-frontend -n patient-embrace --replicas=4
kubectl --context kind-scaling-demo rollout status deployment/patient-embrace-frontend -n patient-embrace
kubectl --context kind-scaling-demo get pods -n patient-embrace -o wide

