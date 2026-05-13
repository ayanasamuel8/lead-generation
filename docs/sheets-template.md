# Google Sheets CRM Template

## Setup Instructions

Create a new Google Spreadsheet and rename the default sheet to `Pipeline`. Add two more sheets named `Rejected` and `Stats`.

---

## Sheet 1: Pipeline

### Row 1 Headers (bold, freeze this row)
Copy exactly as shown (column order matters for n8n mapping):

| A | B | C | D | E | F | G | H | I | J | K | L | M | N |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Timestamp | Name | Email | Company | Title | Score | Tier | ScoreReasons | EmailSubject | Status | FollowUp1 | FollowUp2 | ResearchSummary | Source |

### Column Formatting
- **A (Timestamp):** Format → Date time
- **F (Score):** Format → Number (0 decimal places)
- **J (Status):** Format → dropdown with values: `Sent, Replied, Bounced, Unsubscribed, Skipped`

### Conditional Formatting Rules (Format → Conditional formatting)
Apply to range: `A2:N1000`

| Rule | Format | Color |
|------|--------|-------|
| `=$G2="Hot"` | Background | Red (#F4CCCC) |
| `=$G2="Warm"` | Background | Yellow (#FFF2CC) |
| `=$G2="Cold"` | Background | Gray (#EFEFEF) |
| `=$J2="Replied"` | Background | Green (#D9EAD3) |
| `=$J2="Bounced"` | Background | Orange (#FCE5CD) |

*Note: Apply rules in this order — later rules override earlier ones.*

### Sorting & Filtering
- View → Create a filter (so you can filter by Tier, Status, etc.)
- Sort by column F (Score) descending to see hottest leads first

---

## Sheet 2: Rejected

### Row 1 Headers (bold)

| A | B | C | D | E |
|---|---|---|---|---|
| Timestamp | Name | Email | Company | Reason |

### Conditional Formatting
Apply to `A2:E1000`:
- Always gray background (rejected leads are not actionable)

---

## Sheet 3: Stats

This sheet contains formulas that auto-update as data flows in.

### Layout

| Cell | Label | Formula |
|------|-------|---------|
| A1 | **Pipeline Summary** | *(header, merged)* |
| A3 | Total Leads Processed | |
| B3 | | `=COUNTA(Pipeline!B2:B)` |
| A4 | Hot Leads | |
| B4 | | `=COUNTIF(Pipeline!G2:G,"Hot")` |
| A5 | Warm Leads | |
| B5 | | `=COUNTIF(Pipeline!G2:G,"Warm")` |
| A6 | Cold / Skipped | |
| B6 | | `=COUNTIF(Pipeline!G2:G,"Cold")` |
| A7 | Emails Sent | |
| B7 | | `=COUNTIF(Pipeline!J2:J,"Sent")` |
| A8 | Replies Received | |
| B8 | | `=COUNTIF(Pipeline!J2:J,"Replied")` |
| A9 | Reply Rate | |
| B9 | | `=IF(B7=0,"—",TEXT(B8/B7,"0.0%"))` |
| A10 | Bounce Rate | |
| B10 | | `=IF(B7=0,"—",TEXT(COUNTIF(Pipeline!J2:J,"Bounced")/B7,"0.0%"))` |
| A12 | **Rejected Summary** | *(header)* |
| A13 | Total Rejected | |
| B13 | | `=COUNTA(Rejected!B2:B)` |
| A14 | Missing Fields | |
| B14 | | `=COUNTIF(Rejected!E2:E,"Missing*")` |
| A15 | Invalid Email | |
| B15 | | `=COUNTIF(Rejected!E2:E,"Invalid email*")` |
| A17 | **Score Distribution** | *(header)* |
| A18 | Avg Score (Hot) | |
| B18 | | `=AVERAGEIF(Pipeline!G2:G,"Hot",Pipeline!F2:F)` |
| A19 | Avg Score (Warm) | |
| B19 | | `=AVERAGEIF(Pipeline!G2:G,"Warm",Pipeline!F2:F)` |
| A20 | Max Score | |
| B20 | | `=MAX(Pipeline!F2:F)` |

### Optional: Source Breakdown (if using multiple lead sources)
| Cell | Formula |
|------|---------|
| D3 | Apollo |
| E3 | `=COUNTIF(Pipeline!N2:N,"Apollo")` |
| D4 | LinkedIn |
| E4 | `=COUNTIF(Pipeline!N2:N,"LinkedIn")` |
| D5 | Manual |
| E5 | `=COUNTIF(Pipeline!N2:N,"Manual")` |
| D6 | Other |
| E6 | `=COUNTIFS(Pipeline!N2:N,"<>Apollo",Pipeline!N2:N,"<>LinkedIn",Pipeline!N2:N,"<>Manual",Pipeline!B2:B,"<>")` |

---

## Sharing & Access

1. Share the spreadsheet with yourself (owner)
2. No need to share publicly — n8n accesses it via OAuth2 with your account
3. Copy the spreadsheet ID from the URL and update in n8n nodes:
   `https://docs.google.com/spreadsheets/d/**SPREADSHEET_ID**/edit`
