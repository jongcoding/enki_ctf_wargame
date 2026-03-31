#!/bin/bash
set -euo pipefail

# Usage: ./cleanup.sh <challenge-name> [local|k8s|all]
# Tears down a deployed challenge

CHALLENGE_NAME="${1:?Usage: $0 <challenge-name> [local|k8s|all]}"
MODE="${2:-all}"
CHALLENGE_DIR="$(cd "$(dirname "$0")/.." && pwd)/challenges/${CHALLENGE_NAME}"

echo "=== Cleaning up: ${CHALLENGE_NAME} ==="

cleanup_local() {
  if [ -f "$CHALLENGE_DIR/docker/docker-compose.yml" ]; then
    echo "[*] Stopping local containers..."
    cd "$CHALLENGE_DIR/docker"
    docker-compose down -v 2>/dev/null || true
    echo "[+] Local containers stopped"
  fi
}

cleanup_k8s() {
  if kubectl cluster-info &>/dev/null; then
    if kubectl get namespace "$CHALLENGE_NAME" &>/dev/null; then
      echo "[*] Removing k8s resources..."
      if [ -f "$CHALLENGE_DIR/k8s/kustomization.yaml" ]; then
        cd "$CHALLENGE_DIR/k8s"
        kubectl delete -k . 2>/dev/null || true
      fi
      kubectl delete namespace "$CHALLENGE_NAME" 2>/dev/null || true
      echo "[+] k8s resources removed"
    fi
  fi
}

cleanup_images() {
  echo "[*] Removing Docker images..."
  docker images "enki-ctf/${CHALLENGE_NAME}-*" -q | xargs -r docker rmi -f 2>/dev/null || true
  echo "[+] Docker images removed"
}

case "$MODE" in
  local)
    cleanup_local
    ;;
  k8s)
    cleanup_k8s
    ;;
  all)
    cleanup_local
    cleanup_k8s
    cleanup_images
    ;;
  *)
    echo "[!] Unknown mode: $MODE (use 'local', 'k8s', or 'all')"
    exit 1
    ;;
esac

echo ""
echo "=== Cleanup complete ==="
