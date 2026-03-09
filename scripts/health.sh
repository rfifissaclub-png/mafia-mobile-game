#!/usr/bin/env bash
# Health check for MAFIA backend. Usage: ./scripts/health.sh [base_url]
BASE="${1:-http://localhost:3000}"
curl -sf "$BASE/health" | jq -e '.status == "ok"' || exit 1
echo "Health OK: $BASE"
