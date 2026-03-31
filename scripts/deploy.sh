#!/bin/bash
set -euo pipefail

# Usage: ./deploy.sh <challenge-name> [local|k8s]
# Deploys a challenge either locally (docker-compose) or to k8s

CHALLENGE_NAME="${1:?Usage: $0 <challenge-name> [local|k8s]}"
MODE="${2:-local}"
CHALLENGE_DIR="$(cd "$(dirname "$0")/.." && pwd)/challenges/${CHALLENGE_NAME}"

if [ ! -d "$CHALLENGE_DIR" ]; then
  echo "[!] Challenge directory not found: $CHALLENGE_DIR"
  exit 1
fi

case "$MODE" in
  local)
    echo "=== Deploying locally: ${CHALLENGE_NAME} ==="

    if [ ! -f "$CHALLENGE_DIR/docker/docker-compose.yml" ]; then
      echo "[!] docker-compose.yml not found"
      exit 1
    fi

    # Build first
    "$(dirname "$0")/build.sh" "$CHALLENGE_NAME"

    # Deploy
    cd "$CHALLENGE_DIR/docker"
    docker-compose up -d

    echo ""
    echo "=== Deployed locally ==="
    docker-compose ps
    echo ""
    echo "Access: http://localhost:3000"
    ;;

  k8s)
    echo "=== Deploying to Kubernetes: ${CHALLENGE_NAME} ==="

    # Check kubectl
    if ! kubectl cluster-info &>/dev/null; then
      echo "[!] kubectl not configured or cluster not reachable"
      echo "[*] Falling back to local deployment"
      exec "$0" "$CHALLENGE_NAME" local
    fi

    if [ ! -d "$CHALLENGE_DIR/k8s" ]; then
      echo "[!] k8s directory not found"
      exit 1
    fi

    # Apply manifests
    cd "$CHALLENGE_DIR/k8s"

    if [ -f "kustomization.yaml" ]; then
      kubectl apply -k .
    else
      kubectl apply -f .
    fi

    echo ""
    echo "=== Deployed to Kubernetes ==="
    kubectl -n "$CHALLENGE_NAME" get all
    echo ""
    echo "Access: http://${CHALLENGE_NAME}.ctf.local"
    ;;

  *)
    echo "[!] Unknown mode: $MODE (use 'local' or 'k8s')"
    exit 1
    ;;
esac
