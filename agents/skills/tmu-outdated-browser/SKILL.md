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

## Current status (2026-12-21)

| State | Status |
| --- | --- |
| **Arizona** | High-confidence site identified: East Valley Nursing Academy `#601`. Staff reaching out. Do not re-pull AZ unless asked. |
| **Ohio** | Main `ohio` DB + Ohio - GA4, last 90 days Sep 22 – Dec 20, 2026. Exclusive-day bar found nothing (many concurrent sites). Relaxed ranking: calendar lock + city as confidence check. Top 3 for Chrome OS 14816: Abby’s Angels `#2175`, Companions of Ashland `#1756`, Ally College `#2046`. Live host `oh.tmutest.com`. Lead / Xray / CMA not pulled unless asked. |
| Other states | Not started. Use this skill’s method exactly. |

Arizona live link: `https://az.tmutest.com/facilities/601/edit`  
Version signal: Chrome OS 14816 (below Chrome 111 floor).  
Window used: last 90 days aligned with GA (Sep 8 – Dec 6, 2026 for that pull).

## Hard rules

- **Source of truth** = day×event calendar lock. City is a confidence check, not the picker. Not city share, not soft-split ranking dumps.
- Output table columns: `Rank | Facility | ID | Attempts (90d) | Version | Confidence | Link`
- **No** soft-split / exclusive-day / est. user columns in the staff table.
- **No** city column.
- Live edit links: `https://{state}.tmutest.com/facilities/{id}/edit` (Arizona host prefix `az`).
- Prefer a short list. Default staff ask is the **top 3 most likely** facilities, each with a confidence label.
- Still a proxy (GA has no `facility_id`). Never claim GA proved the facility ID.
- A facility does **not** have to be the only testing site that day. Exclusive-day remains the strongest proof when it exists (Arizona).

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

### 4. Rank likely facilities and label confidence

**Strongest proof:** outdated GA users on days when the facility was the **sole statewide** site with attempts, and that exclusive volume is meaningful (Arizona: `#601`, 229 exclusive-day users).

**When exclusive days are rare** (Ohio: median ~8 facilities/day), still rank, but do not pretend exclusive-day certainty:

1. **Calendar lock:** of the days the facility actually tested, what share also had the outdated GA signal? A site that tests seldom and almost only on outdated-traffic days is stronger than a site that tests constantly.
2. **Spike-day coverage:** how many high-user outdated days the facility was present.
3. **City check (confidence only):** pull GA City for that OS series. Raise confidence when the facility city (or a known geo alias) matches a top GA city. Lower confidence when day overlap looks good but GA city does not match. City is not the picker by itself.
4. Drop always-on sites whose overlap is explained by testing nearly every day.

Confidence labels:

- **High:** exclusive-day proof, or calendar lock plus matching GA city.
- **Medium:** good day lock, weaker city match or shared calendar with peer sites.
- **Low:** mostly co-occurrence with busier calendars.

Return the **top 3** most likely facilities for the main outdated series, with those labels. Do not pad to 10.

Reject:

- City-only guesses with no day lock.
- Soft-split dumps as the staff ranking.
- Always-on sites promoted only because they were present on many GA days.

### 5. Staff table

| Rank | Facility | ID | Attempts (90d) | Version | Confidence | Link |
| --- | --- | ---: | ---: | --- | --- | --- |
| 1 | NAME | id | n | Human-readable version | High / Medium / Low | [edit](https://{state}.tmutest.com/facilities/{id}/edit) |

Version = the outdated GA OS/browser series used in the correlation, written human-readable. Use the state live host prefix (`az`, `oh`, …).

### 6. Repeat for other outdated signals

Run the same day×Date correlation separately for each major outdated OS series (e.g. Chrome OS 14816, then macOS Catalina if volume warrants). Do not merge city-inferred Catalina sites into a Chromebook day proxy table.

## Arizona reference result

Only **East Valley Nursing Academy (TS) `#601`** cleared high confidence for Chrome OS 14816. Soft-split “top 5/10” peers (MedStar, CAC Superstition, etc.) were co-occurrence noise.

## Do not

- Persist UA / `facility_id` into GA or the DB as part of this outreach skill (separate product work).
- Use production admin UI mutations; links are for staff.
- Pad the table to 10 when confidence does not support it.
