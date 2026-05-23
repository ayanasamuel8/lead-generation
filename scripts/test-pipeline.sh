#!/bin/bash
WEBHOOK_URL="http://localhost:5678/webhook/lead-intake"

echo "Testing Lead Generation Pipeline..."
echo "======================================"

# Check jq is available
if ! command -v jq &> /dev/null; then
  echo "WARNING: jq not found. Install with: sudo apt install jq"
  echo "Falling back to raw JSON output..."
  JQ_CMD="cat"
else
  JQ_CMD="jq ."
fi

# Check n8n is running
echo "Checking n8n health..."
HEALTH=$(curl -s http://localhost:5678/healthz)
if [ "$HEALTH" != '{"status":"ok"}' ]; then
  echo "ERROR: n8n is not responding at http://localhost:5678"
  echo "Run: docker compose up -d"
  exit 1
fi
echo "n8n is healthy ✓"
echo ""

LEAD_FILE="$(dirname "$0")/../mock-data/test-leads.json"

if [ ! -f "$LEAD_FILE" ]; then
  echo "ERROR: Test leads file not found at $LEAD_FILE"
  exit 1
fi

COUNT=0
SUCCESS=0
FAILED=0

while IFS= read -r lead; do
  COUNT=$((COUNT + 1))
  name=$(echo "$lead" | python3 -c "import json,sys; d=json.load(sys.stdin); print(d.get('name','(no name)'))" 2>/dev/null || echo "Lead $COUNT")

  echo "[$COUNT] Sending: $name"
  echo "Payload: $lead"

  RESPONSE=$(curl -s -w "\n%{http_code}" -X POST "$WEBHOOK_URL" \
    -H "Content-Type: application/json" \
    -d "$lead")

  HTTP_CODE=$(echo "$RESPONSE" | tail -n1)
  BODY=$(echo "$RESPONSE" | head -n -1)

  if [ "$HTTP_CODE" -ge 200 ] && [ "$HTTP_CODE" -lt 300 ]; then
    echo "Response ($HTTP_CODE):"
    echo "$BODY" | $JQ_CMD
    SUCCESS=$((SUCCESS + 1))
  else
    echo "ERROR (HTTP $HTTP_CODE): $BODY"
    FAILED=$((FAILED + 1))
  fi

  echo "--------------------------------------"
  sleep 2
done < <(python3 -c "import json,sys; leads=json.load(open('$LEAD_FILE')); [print(json.dumps(l)) for l in leads]" 2>/dev/null)

echo ""
echo "======================================"
echo "Done. Sent: $COUNT | Success: $SUCCESS | Failed: $FAILED"
echo "Check your Pipeline sheet and Telegram for results."
