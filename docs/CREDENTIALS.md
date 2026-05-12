# Credentials Reference

This file is a **template only** — never commit real credentials here.
Store actual values in n8n's credential store (Settings → Credentials).

---

## Required Credentials

### 1. Anthropic API Key
- **Used by:** Company Research node, Email Generation node
- **Type:** HTTP Header Auth
- **Header:** `x-api-key`
- **Value:** `sk-ant-api03-...` (starts with `sk-ant-`)
- **Get it:** https://console.anthropic.com/settings/keys
- **Notes:** Ensure your account has Claude claude-opus-4-6 access and sufficient credits

```
Name in n8n:   Anthropic API
Header Name:   x-api-key
Header Value:  sk-ant-YOUR_KEY_HERE
```

---

### 2. Gmail OAuth2
- **Used by:** Send Email node
- **Type:** Gmail OAuth2 API
- **Setup:**
  1. Go to Google Cloud Console → APIs & Services → Credentials
  2. Create OAuth2 Client ID (Desktop app or Web)
  3. Add `http://localhost:5678/rest/oauth2-credential/callback` as redirect URI
  4. In n8n: Credentials → Gmail OAuth2 → paste Client ID + Secret → Authorize

```
Name in n8n:   Gmail OAuth2
Client ID:     YOUR_GOOGLE_CLIENT_ID
Client Secret: YOUR_GOOGLE_CLIENT_SECRET
```

---

### 3. Google Sheets OAuth2
- **Used by:** Log to CRM Sheet, Log Rejected Lead, Log Skipped Lead nodes
- **Type:** Google Sheets OAuth2 API
- **Setup:** Same Google Cloud project as Gmail, same OAuth2 client works
- **Scopes needed:** `https://www.googleapis.com/auth/spreadsheets`

```
Name in n8n:   Google Sheets OAuth2
Client ID:     YOUR_GOOGLE_CLIENT_ID (same as Gmail)
Client Secret: YOUR_GOOGLE_CLIENT_SECRET
```

---

### 4. Telegram Bot (for Hot Lead Alerts)
- **Used by:** Hot Lead Alert node
- **Type:** Telegram API
- **Setup:**
  1. Message @BotFather on Telegram
  2. Send `/newbot` and follow prompts
  3. Copy the bot token
  4. Start a chat with your new bot (required before it can message you)
  5. Get your Chat ID: visit `https://api.telegram.org/bot<TOKEN>/getUpdates` after messaging the bot

```
Name in n8n:   Telegram Bot
Bot Token:     1234567890:AAFxxxxxxxxxxxxxxxxxxxxxx
Chat ID:       -1001234567890 (group) or 123456789 (direct)
```

---

## Optional Credentials

### 5. Clearbit API (Lead Enrichment Enhancement)
- **Used by:** Optional enrichment node (not in base pipeline)
- **Type:** HTTP Header Auth
- **Header:** `Authorization`
- **Value:** `Bearer YOUR_CLEARBIT_KEY`
- **Get it:** https://clearbit.com/platform/enrichment

### 6. Hunter.io API (Email Verification)
- **Used by:** Optional email verification node
- **Type:** Query Auth
- **Key:** `api_key`
- **Value:** `YOUR_HUNTER_KEY`
- **Get it:** https://hunter.io/api-keys

---

## Credential Rotation Checklist

When rotating credentials, update these n8n nodes:

| Credential | Nodes Using It |
|------------|----------------|
| Anthropic API | Company Research, Email Generation |
| Gmail OAuth2 | Send Email |
| Google Sheets OAuth2 | Log to CRM Sheet, Log Rejected, Log Skipped |
| Telegram Bot | Hot Lead Alert |

After updating: open each node, select the new credential, click **Save**, then **Test** the connection.

---

## Security Notes

- Never hardcode credentials in workflow expressions or Code nodes
- Use n8n's credential store — values are encrypted at rest
- Rotate API keys every 90 days
- The `.n8n-api-key` file (used by import script) should be in `.gitignore`
- Google OAuth tokens auto-refresh; Anthropic keys do not expire but should be rotated
