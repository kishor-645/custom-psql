#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 1 || $# -gt 2 ]]; then
  echo "Usage: $0 <namespace> [release-name]"
  echo "Example: $0 dev"
  echo "Optional env: CHART_PATH=./postgresql-0.2.5 VALUES_FILE=values-custom.yaml"
  exit 1
fi

NAMESPACE="$1"
RELEASE_NAME="${2:-postgres-${NAMESPACE}}"
CHART_PATH="${CHART_PATH:-./postgresql-0.2.5}"
VALUES_FILE="${VALUES_FILE:-}"

if ! command -v helm >/dev/null 2>&1; then
  echo "helm is required but not found in PATH"
  exit 1
fi

if [[ ! -f "$CHART_PATH/Chart.yaml" ]]; then
  echo "Chart.yaml not found at: $CHART_PATH"
  exit 1
fi

HELM_ARGS=(
  upgrade --install "$RELEASE_NAME" "$CHART_PATH"
  --namespace "$NAMESPACE"
  --create-namespace
  --set-string "fullnameOverride=$RELEASE_NAME"
  --wait
  --timeout 5m
)

if [[ -n "$VALUES_FILE" ]]; then
  if [[ ! -f "$VALUES_FILE" ]]; then
    echo "VALUES_FILE does not exist: $VALUES_FILE"
    exit 1
  fi
  HELM_ARGS+=(--values "$VALUES_FILE")
fi

echo "Release: $RELEASE_NAME | Namespace: $NAMESPACE | Chart: $CHART_PATH"
helm "${HELM_ARGS[@]}"

echo "PostgreSQL deployed: release '$RELEASE_NAME' in namespace '$NAMESPACE'"
