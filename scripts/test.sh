#!/bin/bash
set -euo pipefail

# Usage: ./test.sh <challenge-name> [target-url]
# Runs the solver against a deployed challenge

CHALLENGE_NAME="${1:?Usage: $0 <challenge-name> [target-url]}"
TARGET="${2:-http://localhost:3000}"
CHALLENGE_DIR="$(cd "$(dirname "$0")/.." && pwd)/challenges/${CHALLENGE_NAME}"

if [ ! -d "$CHALLENGE_DIR" ]; then
  echo "[!] Challenge directory not found: $CHALLENGE_DIR"
  exit 1
fi

SOLVER="$CHALLENGE_DIR/test/solve.py"
FLAG_FILE="$CHALLENGE_DIR/flag.txt"

if [ ! -f "$SOLVER" ]; then
  echo "[!] Solver not found: $SOLVER"
  exit 1
fi

if [ ! -f "$FLAG_FILE" ]; then
  echo "[!] Flag file not found: $FLAG_FILE"
  exit 1
fi

echo "=== Testing challenge: ${CHALLENGE_NAME} ==="
echo "[*] Target: $TARGET"
echo ""

# Wait for service to be ready
echo "[*] Waiting for service..."
for i in $(seq 1 30); do
  if curl -s -o /dev/null -w "%{http_code}" "$TARGET" | grep -q "200\|301\|302"; then
    echo "[+] Service is ready"
    break
  fi
  if [ "$i" -eq 30 ]; then
    echo "[!] Service not responding after 30 seconds"
    exit 1
  fi
  sleep 1
done

echo ""
echo "[*] Running solver..."
echo "---"
RESULT=$(python3 "$SOLVER" "$TARGET" 2>&1)
echo "$RESULT"
echo "---"
echo ""

# Extract flag from solver output
SOLVE_FLAG=$(echo "$RESULT" | grep -oP 'FLAG\{[^}]+\}' | head -1)
REAL_FLAG=$(cat "$FLAG_FILE" | tr -d '[:space:]')

if [ -z "$SOLVE_FLAG" ]; then
  echo "[!] FAIL: Solver did not produce a flag"
  exit 1
fi

if [ "$SOLVE_FLAG" = "$REAL_FLAG" ]; then
  echo "[+] PASS: Flag matches!"
  echo "    Flag: $SOLVE_FLAG"
  exit 0
else
  echo "[!] FAIL: Flag mismatch"
  echo "    Expected: $REAL_FLAG"
  echo "    Got:      $SOLVE_FLAG"
  exit 1
fi
