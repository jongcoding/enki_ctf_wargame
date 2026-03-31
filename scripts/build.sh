#!/bin/bash
set -euo pipefail

# Usage: ./build.sh <challenge-name>
# Builds all Docker images for a challenge

CHALLENGE_NAME="${1:?Usage: $0 <challenge-name>}"
CHALLENGE_DIR="$(cd "$(dirname "$0")/.." && pwd)/challenges/${CHALLENGE_NAME}"

if [ ! -d "$CHALLENGE_DIR" ]; then
  echo "[!] Challenge directory not found: $CHALLENGE_DIR"
  exit 1
fi

echo "=== Building challenge: ${CHALLENGE_NAME} ==="

# Build main app
if [ -d "$CHALLENGE_DIR/src/app" ]; then
  echo "[*] Building app image..."
  docker build -t "enki-ctf/${CHALLENGE_NAME}-app:latest" \
    -f "$CHALLENGE_DIR/src/app/Dockerfile" \
    "$CHALLENGE_DIR/src/app/"
  echo "[+] App image built"
fi

# Build admin bot
if [ -d "$CHALLENGE_DIR/src/bot" ]; then
  echo "[*] Building bot image..."
  docker build -t "enki-ctf/${CHALLENGE_NAME}-bot:latest" \
    -f "$CHALLENGE_DIR/src/bot/Dockerfile" \
    "$CHALLENGE_DIR/src/bot/"
  echo "[+] Bot image built"
fi

# Build internal service
if [ -d "$CHALLENGE_DIR/src/internal" ]; then
  echo "[*] Building internal image..."
  docker build -t "enki-ctf/${CHALLENGE_NAME}-internal:latest" \
    -f "$CHALLENGE_DIR/src/internal/Dockerfile" \
    "$CHALLENGE_DIR/src/internal/"
  echo "[+] Internal image built"
fi

echo ""
echo "=== Build complete ==="
docker images | grep "enki-ctf/${CHALLENGE_NAME}"
