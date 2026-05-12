# Lead Generation Pipeline — Architecture & Reference

## Architecture Diagram

```
┌──────────────────────────────────────────────────────────────────────────────────┐
│                       AI-POWERED LEAD GENERATION PIPELINE                        │
└──────────────────────────────────────────────────────────────────────────────────┘

  INPUT TRIGGERS
  ┌─────────────────┐   ┌─────────────────────┐
  │  Webhook POST   │   │  Google Sheets Row  │
  │  /lead-intake   │   │  Added Trigger      │
  └────────┬────────┘   └──────────┬──────────┘
           └─────────────┬─────────┘
                         │
                         ▼
           ┌─────────────────────────┐
           │  Data Validation &      │
           │  Cleaning (Code)        │
           └────────────┬────────────┘
                        │
                ┌───────┴───────┐
                │   Rejected?   │
                └───┬───────┬───┘
            YES ◄───┘       └───► NO
             │                    │
             ▼                    ▼
  ┌─────────────────┐  ┌─────────────────────┐
  │  Log → Rejected │  │  Company Research   │
  │  Sheet          │  │  (Claude API)       │
  └─────────────────┘  └──────────┬──────────┘
                                   │
                                   ▼
                       ┌───────────────────────┐
                       │  Parse Research        │
                       │  Response (Code)       │
                       └──────────┬────────────┘
                                  │
                                  ▼
                       ┌───────────────────────┐
                       │  Lead Scoring Engine   │
                       │  (Code — 6 signals)    │
                       └──────────┬────────────┘
                                  │
                          ┌───────┴───────┐
                          │  Tier = Cold? │
                          └───┬───────┬───┘
                      YES ◄───┘       └───► NO (Hot/Warm)
                       │                    │
                       ▼                    ▼
            ┌──────────────────┐  ┌─────────────────────┐
            │  Log → Pipeline  │  │  Email Generation   │
            │  Sheet (Skipped) │  │  (Claude API)       │
            └──────────────────┘  └──────────┬──────────┘
                                              │
                                              ▼
                                  ┌─────────────────────┐
                                  │  Parse Email         │
                                  │  Response (Code)     │
                                  └──────────┬──────────┘
                                             │
                                             ▼
                                  ┌─────────────────────┐
                                  │  Send Email (Gmail) │
                                  └──────────┬──────────┘
                                             │
                                             ▼
                                  ┌─────────────────────┐
                                  │  Log → Pipeline      │
                                  │  CRM Sheet           │
                                  └──────────┬──────────┘
                                             │
                                     ┌───────┴───────┐
                                     │  Tier = Hot?  │
                                     └───┬───────┬───┘
                                 NO ◄───┘       └───► YES
                                  │                   │
                                  ▼                   ▼
                               [END]     ┌────────────────────┐
                                         │  Telegram Hot Lead  │
                                         │  Alert 🔥           │
                                         └────────────────────┘
```

---

## Node-by-Node Breakdown

| # | Node Name | Type | Purpose |
|---|-----------|------|---------|
| 1 | Webhook Trigger | `n8n-nodes-base.webhook` | Accepts POST /lead-intake |
| 2 | Sheet Trigger | `n8n-nodes-base.googleSheetsTrigger` | Fires on new row in Leads sheet |
| 3 | Data Validation & Cleaning | `n8n-nodes-base.code` | Validates, normalizes, rejects bad data |
| 4 | Validation Gate | `n8n-nodes-base.if` | Routes rejected vs. clean leads |
| 5 | Company Research | `n8n-nodes-base.httpRequest` | Calls Claude API for company intel |
| 6 | Parse Research Response | `n8n-nodes-base.code` | Extracts JSON from Claude response |
| 7 | Lead Scoring | `n8n-nodes-base.code` | Scores 0–100 across 6 signals |
| 8 | Score Filter | `n8n-nodes-base.if` | Routes Cold vs. Hot/Warm |
| 9 | Email Generation | `n8n-nodes-base.httpRequest` | Calls Claude API for personalized email |
| 10 | Parse Email Response | `n8n-nodes-base.code` | Extracts subject + body from Claude |
| 11 | Send Email | `n8n-nodes-base.gmail` | Sends outreach email via Gmail |
| 12 | Log to CRM Sheet | `n8n-nodes-base.googleSheets` | Appends full lead record to Pipeline |
| 13 | Hot Lead Check | `n8n-nodes-base.if` | Routes Hot vs. Warm |
| 14 | Hot Lead Alert | `n8n-nodes-base.telegram` | Sends Telegram notification |
| 15 | Log Rejected Lead | `n8n-nodes-base.googleSheets` | Appends to Rejected sheet |
| 16 | Log Skipped Lead | `n8n-nodes-base.googleSheets` | Appends Cold to Pipeline as Skipped |

---

## Scoring Criteria

| Signal | Condition | Points |
|--------|-----------|--------|
| Company Size | 10–200 employees | +20 |
| Tech Company | `isTechCompany = true` | +15 |
| Decision Maker | Title contains: head, vp, ceo, cto, coo, founder, director, chief | +25 |
| Recent Funding | Funded in last 2 years | +20 |
| LinkedIn Present | URL contains `linkedin.com` | +10 |
| Business Email | Domain not in gmail/yahoo/hotmail/outlook | +10 |
| **Maximum** | | **100** |

### Tier Thresholds
| Score | Tier | Action |
|-------|------|--------|
| 70–100 | 🔥 Hot | Email sent + Telegram alert |
| 40–69 | 🌤 Warm | Email sent, no alert |
| 0–39 | ❄️ Cold | Skipped, logged only |

---

## CRM Sheet Column Reference

### Pipeline Sheet
| Column | Description | Example |
|--------|-------------|---------|
| Timestamp | ISO 8601 UTC | `2026-05-14T09:23:11.000Z` |
| Name | Full name (trimmed) | `Sarah Johnson` |
| Email | Lowercase normalized | `sarah@techstartup.io` |
| Company | Company name (trimmed) | `TechStartup` |
| Title | Job title | `Head of Operations` |
| Score | 0–100 integer | `75` |
| Tier | Hot / Warm / Cold | `Hot` |
| ScoreReasons | Comma-separated reasons | `+25 decision maker, +20 size` |
| EmailSubject | Generated subject line | `Quick question about TechStartup` |
| Status | Sent / Skipped / Replied | `Sent` |
| FollowUp1 | Follow-up 1 date/notes | (manually updated) |
| FollowUp2 | Follow-up 2 date/notes | (manually updated) |
| ResearchSummary | Claude's company summary | `TechStartup builds...` |
| Source | Lead source | `Apollo` |

---

## Trigger Methods

### Method 1: Webhook POST
```bash
curl -X POST http://localhost:5678/webhook/lead-intake \
  -H "Content-Type: application/json" \
  -d '{"name":"Sarah Johnson","email":"sarah@techstartup.io","company":"TechStartup","title":"Head of Operations"}'
```

### Method 2: Google Sheets Row Added
Add a new row to the **Leads** sheet — the Sheet Trigger fires automatically within ~30 seconds.

### Method 3: Test Script
```bash
bash scripts/test-pipeline.sh
```
Sends all 3 mock leads sequentially with 2-second gaps.

### Method 4: Manual n8n Execution
Open http://localhost:5678 → open the workflow → click **Execute Workflow** → paste sample payload in the webhook trigger.

---

## Reading the Dashboard (Pipeline Sheet)

1. **Sort by Score descending** to see hottest leads at top
2. **Filter Tier = Hot** to see only high-priority leads
3. **Filter Status = Sent** to see pending follow-ups
4. **Update Status to "Replied"** manually when a lead responds
5. **Set FollowUp1/FollowUp2** with your follow-up dates

Conditional formatting makes this visual:
- 🔴 Red row = Hot lead
- 🟡 Yellow row = Warm lead
- ⬜ Gray row = Cold/Skipped
- 🟢 Green row = Replied

---

## Error Handling Reference

| Error Scenario | Handling |
|----------------|----------|
| Missing required field (name/email/company) | Rejected → logged to Rejected sheet with reason |
| Invalid email format | Rejected → logged with "Invalid email format" |
| Claude API returns non-JSON | Falls back to safe defaults (companySize=50, industry=Unknown) |
| Email generation fails to parse | Falls back to template email with company name |
| Gmail send fails | n8n built-in retry (3 attempts, exponential backoff) |
| Google Sheets quota exceeded | n8n built-in retry queue |
