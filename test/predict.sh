#!/usr/bin/env bash
set -euo pipefail

SERVICE_NAME="sklearn-iris-predictor"
NAMESPACE="default"
LOCAL_PORT="8080"
SERVICE_PORT="80"

kubectl wait --for=condition=Ready --timeout=300s \
  inferenceservice/sklearn-iris -n "${NAMESPACE}"

kubectl port-forward -n "${NAMESPACE}" "service/${SERVICE_NAME}" "${LOCAL_PORT}:${SERVICE_PORT}" &
PF_PID=$!
trap 'kill ${PF_PID} 2>/dev/null || true' EXIT

sleep 5

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

curl -sS \
  -H "Content-Type: application/json" \
  "http://localhost:${LOCAL_PORT}/v1/models/sklearn-iris:predict" \
  -d @"${SCRIPT_DIR}/iris-input.json"

echo
