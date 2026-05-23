#!/bin/bash
N8N_URL="http://localhost:5678"
WORKFLOW_FILE="$(dirname "$0")/../workflows/lead-generation-pipeline.json"
API_KEY_FILE="$(dirname "$0")/../.n8n-api-key"

echo "Importing Lead Generation Pipeline into n8n..."
echo "==============================================="

# Check n8n is running
echo "Checking n8n health..."
HEALTH=$(curl -s "$N8N_URL/healthz")
if [ "$HEALTH" != '{"status":"ok"}' ]; then
  echo "ERROR: n8n is not running at $N8N_URL"
  echo "Run: docker compose up -d && sleep 5"
  exit 1
fi
echo "n8n is healthy ✓"

# Check workflow file exists
if [ ! -f "$WORKFLOW_FILE" ]; then
  echo "ERROR: Workflow file not found at $WORKFLOW_FILE"
  exit 1
fi
echo "Workflow file found ✓"

# Get API key
if [ -f "$API_KEY_FILE" ]; then
  API_KEY=$(cat "$API_KEY_FILE" | tr -d '[:space:]')
elif [ -n "$N8N_API_KEY" ]; then
  API_KEY="$N8N_API_KEY"
else
  echo ""
  echo "API key not found. Options:"
  echo "  1. Create file: echo 'YOUR_KEY' > .n8n-api-key"
  echo "  2. Set env var: export N8N_API_KEY=YOUR_KEY"
  echo "  3. Get key from: $N8N_URL/settings/api"
  echo ""
  read -rp "Enter your n8n API key (or press Enter to skip): " API_KEY
  if [ -z "$API_KEY" ]; then
    echo "Skipping API import. To import manually:"
    echo "  1. Open $N8N_URL"
    echo "  2. Workflows → Import from File"
    echo "  3. Select $WORKFLOW_FILE"
    exit 0
  fi
fi

# Import the workflow
echo "Importing workflow..."
RESPONSE=$(curl -s -X POST "$N8N_URL/api/v1/workflows" \
  -H "Content-Type: application/json" \
  -H "X-N8N-API-KEY: $API_KEY" \
  -d @"$WORKFLOW_FILE")

# Check response
if echo "$RESPONSE" | python3 -c "import json,sys; d=json.load(sys.stdin); print(d.get('id',''))" 2>/dev/null | grep -q .; then
  WORKFLOW_ID=$(echo "$RESPONSE" | python3 -c "import json,sys; d=json.load(sys.stdin); print(d.get('id',''))")
  echo ""
  echo "✅ Workflow imported successfully!"
  echo "   ID: $WORKFLOW_ID"
  echo ""
  echo "Next steps:"
  echo "  1. Open $N8N_URL/workflow/$WORKFLOW_ID"
  echo "  2. Configure credentials (see docs/CREDENTIALS.md)"
  echo "  3. Update YOUR_SPREADSHEET_ID in Google Sheets nodes"
  echo "  4. Toggle the workflow Active"
  echo "  5. Test with: bash scripts/test-pipeline.sh"
else
  echo ""
  echo "Response: $RESPONSE"
  echo ""
  echo "If the import failed, try the manual approach:"
  echo "  1. Open $N8N_URL"
  echo "  2. Workflows → Import from File"
  echo "  3. Select $WORKFLOW_FILE"
fi
