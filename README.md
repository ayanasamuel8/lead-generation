# AI-Powered Lead Generation Pipeline

![n8n](https://img.shields.io/badge/n8n-self--hosted-EA4B71?logo=n8n&logoColor=white)
![Groq](https://img.shields.io/badge/Groq-LLaMA_3.3_70B-F55036?logo=groq&logoColor=white)
![Google Sheets](https://img.shields.io/badge/Google_Sheets-CRM-34A853?logo=googlesheets&logoColor=white)
![Gmail](https://img.shields.io/badge/Gmail-outreach-EA4335?logo=gmail&logoColor=white)
![Telegram](https://img.shields.io/badge/Telegram-alerts-2CA5E0?logo=telegram&logoColor=white)
![JavaScript](https://img.shields.io/badge/JavaScript-scoring_engine-F7DF1E?logo=javascript&logoColor=black)
![License](https://img.shields.io/badge/license-MIT-blue)

Fully automated B2B lead generation and personalized outreach using n8n + Groq AI. Ingests raw leads, enriches them with AI research, scores by 6 buying signals, generates hyper-personalized cold emails, sends them, logs everything to a CRM sheet, and fires a hot-lead alert in real time.

## What it does

1. **Accepts leads** via webhook POST or Google Sheets row-added trigger
2. **Validates & cleans** input — rejects malformed records to a Rejected sheet
3. **Researches companies** using Claude AI (industry, size, tech stack, funding status)
4. **Scores leads 0–100** across 6 signals: company size, tech company status, decision-maker title, recent funding, LinkedIn presence, business email domain
5. **Generates personalized emails** via Claude AI — each email references the specific company and pain point
6. **Sends the email** via Gmail with BCC logging
7. **Logs to CRM** (Google Sheets) with full lead data, score, and email subject
8. **Alerts on hot leads** (score ≥ 70) via Telegram with a rich summary card

## Architecture

```
Webhook POST ──┐
               ├──► Data Validation ──► [Validation Gate]
Sheet Trigger ─┘                              │
                                     rejected │ valid
                                         ▼    │
                                   Rejected   ▼
                                   Sheet    Company Research (Claude)
                                              │
                                              ▼
                                   Parse Research Response
                                              │
                                              ▼
                                      Lead Scoring (0-100)
                                              │
                                         cold │ hot/warm
                                          ▼   │
                                      Skipped ▼
                                      (Sheet) Email Generation (Claude)
                                              │
                                              ▼
                                      Send Email (Gmail)
                                              │
                                              ▼
                                      Log to Pipeline Sheet
                                              │
                                         warm │ hot
                                          ▼   │
                                        [END] ▼
                                         Telegram Alert 🔥
```

## Quick Start

```bash
# 1. Start n8n
docker compose up -d

# 2. Verify it's running
curl -s http://localhost:5678/healthz

# 3. Open n8n and import the workflow
open http://localhost:5678
# Workflows → Import from File → select workflows/lead-generation-pipeline.json

# 4. Configure credentials
# See docs/CREDENTIALS.md for step-by-step instructions

# 5. Create Google Sheets CRM
# See docs/sheets-template.md for exact column setup

# 6. Activate the workflow (toggle in n8n)

# 7. Test with mock data
bash scripts/test-pipeline.sh
```

## Tech Stack

| Component | Purpose |
|-----------|---------|
| n8n (self-hosted) | Workflow automation engine |
| Claude API (claude-opus-4-6) | Company research + email generation |
| Google Sheets | CRM dashboard + data storage |
| Gmail / SMTP | Outreach email delivery |
| Telegram Bot | Hot lead real-time alerts |

## Pipeline Nodes

| # | Node | Purpose |
|---|------|---------|
| 1 | Webhook Trigger | Accepts POST /lead-intake |
| 2 | Sheet Trigger | Fires on new Google Sheet row |
| 3 | Data Validation | Validates, normalizes, flags missing/bad data |
| 4 | Validation Gate | Routes valid vs. rejected leads |
| 5 | Company Research | Claude API: industry, size, funding, tech stack |
| 6 | Parse Research | Extracts JSON from Claude response |
| 7 | Lead Scoring | 6-signal scoring engine (0–100) |
| 8 | Score Filter | Routes Cold leads to skip, Hot/Warm to email |
| 9 | Email Generation | Claude API: personalized subject + body |
| 10 | Parse Email | Extracts subject/body from Claude response |
| 11 | Send Email | Gmail with BCC logging |
| 12 | Log to CRM | Appends full record to Pipeline sheet |
| 13 | Hot Lead Check | Routes Hot leads to Telegram alert |
| 14 | Hot Lead Alert | Telegram notification with score card |
| 15 | Log Rejected | Appends invalid leads to Rejected sheet |
| 16 | Log Skipped | Appends cold leads to Pipeline as Skipped |
| 17 | Respond to Webhook | Returns JSON response to caller |

## Scoring Logic

| Signal | Condition | Points |
|--------|-----------|--------|
| Company size | 10–200 employees | +20 |
| Tech company | AI-classified as tech | +15 |
| Decision maker | head / vp / ceo / cto / coo / founder / director | +25 |
| Recent funding | Funded in last 2 years | +20 |
| LinkedIn | Profile URL present | +10 |
| Business email | Not gmail/yahoo/hotmail/outlook | +10 |
| **Max** | | **100** |

- **Hot (≥70):** Email sent + Telegram alert
- **Warm (40–69):** Email sent, no alert
- **Cold (<40):** Skipped, logged only

## Webhook Usage

```bash
curl -X POST http://localhost:5678/webhook/lead-intake \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Sarah Johnson",
    "email": "sarah@techstartup.io",
    "company": "TechStartup",
    "title": "Head of Operations",
    "linkedin": "linkedin.com/in/sarahjohnson",
    "website": "techstartup.io",
    "source": "Apollo"
  }'
```

**Required fields:** `name`, `email`, `company`
**Optional fields:** `title`, `linkedin`, `website`, `source`

## Documentation

- [`docs/PIPELINE.md`](docs/PIPELINE.md) — Architecture, node breakdown, scoring table, CRM column reference
- [`docs/SETUP.md`](docs/SETUP.md) — Step-by-step setup guide
- [`docs/CREDENTIALS.md`](docs/CREDENTIALS.md) — All credentials needed and how to configure them
- [`docs/sheets-template.md`](docs/sheets-template.md) — Google Sheets structure and formula reference

## Project Structure

```
lead-generation/
├── docker-compose.yml          # n8n Docker setup
├── README.md
├── workflows/
│   └── lead-generation-pipeline.json   # Import this into n8n
├── docs/
│   ├── PIPELINE.md             # Full architecture reference
│   ├── SETUP.md                # Setup guide
│   ├── CREDENTIALS.md          # Credential templates
│   └── sheets-template.md      # Google Sheets CRM setup
├── mock-data/
│   └── test-leads.json         # 6 test leads covering all paths
└── scripts/
    ├── test-pipeline.sh        # Send test leads to webhook
    └── import-workflow.sh      # Import workflow via n8n API
```
