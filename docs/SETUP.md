# Setup Guide

## Prerequisites
- Docker + Docker Compose installed
- n8n running (`docker compose up -d`)
- Google account with Sheets + Gmail access
- Anthropic API key
- Telegram Bot token (optional, for hot lead alerts)

---

## Step 1: Start n8n

```bash
cd ~/Documents/work/lead-generation
docker compose up -d

# Verify it's running
curl -s http://localhost:5678/healthz
# Expected: {"status":"ok"}
```

Open http://localhost:5678 and complete the n8n account setup (first-time only).

---

## Step 2: Configure Credentials in n8n

Go to **Settings → Credentials → Add Credential** for each of the following:

### 2.1 Anthropic API
- Credential type: `HTTP Header Auth`
- Name: `Anthropic API`
- Header name: `x-api-key`
- Header value: `sk-ant-...` (your Anthropic API key)

### 2.2 Gmail OAuth2
- Credential type: `Gmail OAuth2 API`
- Follow the OAuth2 flow to connect your Google account
- Grant permission to: Send emails, Read/compose

### 2.3 Google Sheets OAuth2
- Credential type: `Google Sheets OAuth2 API`
- Use the same Google account as Gmail
- Grant permission to: Read/write spreadsheets

### 2.4 Telegram Bot
- Credential type: `Telegram API`
- Go to @BotFather on Telegram → `/newbot`
- Copy the bot token
- Paste into n8n: Bot token field

---

## Step 3: Create Google Sheets CRM

Create a new Google Spreadsheet and add 3 sheets:

### Sheet 1: Pipeline
Row 1 headers (bold):
```
Timestamp | Name | Email | Company | Title | Score | Tier | ScoreReasons | EmailSubject | Status | FollowUp1 | FollowUp2 | ResearchSummary | Source
```

### Sheet 2: Rejected
Row 1 headers (bold):
```
Timestamp | Name | Email | Company | Reason
```

### Sheet 3: Stats
Add formulas (see `docs/sheets-template.md` for full formula list).

Copy the spreadsheet ID from the URL:
`https://docs.google.com/spreadsheets/d/SPREADSHEET_ID/edit`

---

## Step 4: Update Workflow with Your IDs

After importing the workflow (Step 5), update these nodes:

| Node | Field to update | Value |
|------|-----------------|-------|
| Log to CRM Sheet | Spreadsheet ID | Your Google Sheet ID |
| Log Rejected Lead | Spreadsheet ID | Your Google Sheet ID |
| Log Skipped Lead | Spreadsheet ID | Your Google Sheet ID |
| Hot Lead Alert | Chat ID | Your Telegram chat ID |
| Send Email | BCC Email | Your logging email |

**How to find your Telegram Chat ID:**
1. Start a conversation with your bot
2. Visit: `https://api.telegram.org/bot<YOUR_TOKEN>/getUpdates`
3. Find the `chat.id` field in the response

---

## Step 5: Import the Workflow

### Option A: Via n8n UI
1. Open http://localhost:5678
2. Click **Workflows → Import from File**
3. Select `workflows/lead-generation-pipeline.json`
4. Click **Save**

### Option B: Via API Script
```bash
# First get your n8n API key from Settings → API
echo "YOUR_API_KEY" > .n8n-api-key
bash scripts/import-workflow.sh
```

---

## Step 6: Activate the Workflow

1. Open the imported workflow
2. Click the **Active** toggle (top right)
3. The webhook URL becomes live: `http://localhost:5678/webhook/lead-intake`

---

## Step 7: Test with Mock Data

```bash
bash scripts/test-pipeline.sh
```

This sends 3 test leads:
1. **Sarah Johnson** (Head of Operations, business email + LinkedIn) → should score ~75, Hot
2. **Mike Chen** (personal Gmail, no LinkedIn, no website) → should score ~10, Cold
3. **Ayana Bekele** (CEO, fintech, business email + LinkedIn) → should score ~90, Hot

---

## Environment Variables (Optional)

For production or CI environments, you can pass these via `.env` file:

```env
N8N_URL=http://localhost:5678
ANTHROPIC_API_KEY=sk-ant-...
GOOGLE_SHEET_ID=your-sheet-id
TELEGRAM_CHAT_ID=your-chat-id
TELEGRAM_BOT_TOKEN=your-bot-token
GMAIL_BCC=logs@yourdomain.com
```

n8n reads its own env vars via the Docker Compose file. External credentials are managed inside n8n's credential store (not env vars).

---

## Troubleshooting

| Issue | Fix |
|-------|-----|
| Webhook returns 404 | Workflow must be **Active** |
| Gmail "auth error" | Re-authorize OAuth2 credentials |
| Claude returns empty | Check Anthropic API key has credits |
| Sheets "not found" | Verify spreadsheet ID and sheet tab names match exactly |
| Telegram not sending | Confirm bot has been messaged first (bots can't initiate) |
