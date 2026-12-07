---
name: tmu-outdated-browser
description: >-
  Find TMU test sites affected by outdated browsers via GA4 day×event
  correlation, then return high-confidence live facility edit links for staff
  outreach. Use when the user asks for outdated-browser sites, browser upgrade
  outreach, GA affected facilities, or to continue the per-state outdated
  browser workflow after Arizona.
---

# TMU Outdated Browser Outreach

Per-state workflow: load the state DB, pull GA4 outdated-browser traffic, correlate by **day × test event**, and return only **high-confidence** live facility edit links for staff outreach.

Do **not** use city→facility share inference as the source of truth. That method was rejected as too imprecise.

## Kickoff

Accept any of:

- “Outdated browser sites for {state}”
- “Continue outdated browser outreach” / next state after Arizona
- GA / affected Chromebook / browser upgrade facility outreach

Staff load the latest state DB first and say the state is ready (same pattern as Arizona).

## Current status (2026-12-07)

| State | Status |
| --- | --- |
| **Arizona** | High-confidence site identified: East Valley Nursing Academy `#601`. Staff reaching out. Do not re-pull AZ unless asked. |
| Other states | Not started. Use this skill’s method exactly. |

Arizona live link: `https://az.tmutest.com/facilities/601/edit`  
Version signal: Chrome OS 14816 (below Chrome 111 floor).  
Window used: last 90 days aligned with GA (Sep 8 – Dec 6, 2026 for that pull).

## Hard rules

- **Source of truth** = day×event proxy with a **high confidence** bar (below). Not city share, not soft-split ranking dumps.
- Output table columns only: `Rank | Facility | ID | Attempts (90d) | Version | Link`
- **No** soft-split / exclusive-day / est. user columns in the staff table.
- **No** city column.
- Live edit links: `https://{state}.tmutest.com/facilities/{id}/edit` (Arizona host prefix `az`).
- Include a facility only when confidence is **high**. Prefer a short list (often 0–few sites) over a padded top 10.
- Still a proxy (GA has no `facility_id`). Never claim GA proved the facility ID; say day×event high confidence.

## Outdated floor (match app policy)

Treat as outdated when below:

- Chrome / Edge **111**
- Safari **16.4**
- Firefox **128**

Chrome OS platform builds like **14816.*** map below the Chrome 111 floor (school Chromebook fleets). Prefer OS-with-version rows that look like stuck fleets with long engagement, not bounce-only traffic.

## Procedure

### 1. Confirm state DB

- Herd MySQL socket: `/tmp/mysql_3306.sock` (typical).
- DB name matches the state app (e.g. `arizona`).
- Event dates must overlap the GA window. If the dump is stale vs GA, stop and ask staff to refresh the DB.

### 2. Pull GA4 Tech details

- Property: that state’s GA4 property under TMU.
- Report: **Tech → Tech details**.
- Primary dimension: **OS with version**.
- Date range: **last 90 days** (record the exact range).
- Filter to outdated OS/browser rows (e.g. OS contains `14816`, or macOS below supported, etc.).
- Switch secondary dimension to **Date** (Time → Date).
- Extract every day with active users for that outdated signal (paginate until complete).
- Optional check: secondary **City** once to see geographic concentration (Mesa dominated AZ 14816) — city is context only, not the facility picker.

Browser MCP / headed GA is fine; keep the session unlocked when done.

### 3. Correlate with test events

For the same date window, query facilities that had knowledge or skill attempts that day:

```sql
SELECT DATE_FORMAT(te.test_date,'%Y%m%d') AS d, f.id, f.name, UPPER(f.city) AS city,
  SUM((SELECT COUNT(*) FROM testattempts ta WHERE ta.testevent_id = te.id) +
      (SELECT COUNT(*) FROM skillattempts sa WHERE sa.testevent_id = te.id)) AS attempts
FROM testevents te
JOIN facilities f ON f.id = te.facility_id
WHERE te.test_date BETWEEN '{start}' AND '{end}'
GROUP BY d, f.id, f.name, city
HAVING attempts > 0;
```

Also compute per-facility attempt totals for the same window (for the Attempts column).

### 4. High-confidence bar (required)

A facility is **high confidence** only if outdated GA active users land on days when it was the **sole statewide facility with attempts**, and that exclusive volume is **meaningful** (Arizona bar used: exclusive-day users **≥ 5**; `#601` had **229** across **29** exclusive days).

Reject / omit:

- Soft-split shares from days shared with a dominant site (calendar co-occurrence ≠ proof).
- City-only guesses (“biggest Mesa site”).
- Facilities that only appear when soft-splitting GA users across everyone testing that day.
- Tiny exclusive blips (e.g. 1 user on one exclusive day).

Independent check (optional): GA days where the candidate had events and the dominant site did **not**. If almost all signal disappears without the dominant site, do not promote co-runners.

If nothing clears the bar, say so and show no padded list.

### 5. Staff table

One row per high-confidence facility, ranked by exclusive-day strength then attempts:

| Rank | Facility | ID | Attempts (90d) | Version | Link |
| --- | --- | ---: | ---: | --- | --- |
| 1 | NAME | id | n | Human-readable version (e.g. Chrome OS 14816 (below Chrome 111)) | [edit](https://{state}.tmutest.com/facilities/{id}/edit) |

Version = the outdated GA OS/browser series used in the correlation, written human-readable.

### 6. Repeat for other outdated signals

Run the same day×Date correlation separately for each major outdated OS series (e.g. Chrome OS 14816, then macOS Catalina if volume warrants). Do not merge city-inferred Catalina sites into a Chromebook day proxy table.

## Arizona reference result

Only **East Valley Nursing Academy (TS) `#601`** cleared high confidence for Chrome OS 14816. Soft-split “top 5/10” peers (MedStar, CAC Superstition, etc.) were co-occurrence noise.

## Do not

- Persist UA / `facility_id` into GA or the DB as part of this outreach skill (separate product work).
- Use production admin UI mutations; links are for staff.
- Pad the table to 10 when confidence does not support it.
