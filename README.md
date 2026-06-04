# chicago-taxi-qa
A QA-focused project that validates database fundamentals and HTTP server log analysis in a Chicago taxi dispatch environment. The repository demonstrates defect detection with log inspection, SQL analytics with aggregation and joins, and conditional classification for debugging and root-cause assessment.

---

## Repository structure
```
chicago-taxi-qa/
│
├── README.md
│
├── scripts/
│   ├── console/
│   │   ├── exercise1_grep_ip.sh         # Filter requests by IP prefix using grep -RE
│   │   └── exercise2_bug1.sh            # Classify HTTP 400/500 errors into separate files
│   │
│   └── sql/
│       ├── exercise1_count_cabs.sql     # COUNT(DISTINCT) — unique vehicle count
│       ├── exercise2_companies.sql      # GROUP BY + HAVING — fleets with < 100 vehicles
│       ├── exercise3_weather_case.sql   # CASE — classify weather Good/Bad
│       └── exercise4_trips_join.sql     # LEFT JOIN — trips per company for a given period
│
├── bug1/
│   ├── main.txt                         # Logs from 30/12/2019 with 400 and 500 status codes
│   └── events/
│       ├── 400.txt                      # Filtered logs for 400 errors
│       └── 500.txt                      # Filtered logs for 500 errors
│
└── queries/
    └── db_diagram.svg                   # Table relationship diagram
```

---

## Technical stack

| Component | Detail |
|---|---|
| Database | PostgreSQL (`chicago_taxi`) |
| DB user | `morty` |
| Tables | `trips`, `cabs`, `weather_records`, `neighborhoods` |
| Log environment | Remote server — `logs/2019/12/` |
| Languages | SQL, Bash |
 
---

## Entity relationship overview

```
trips (PK: trip_id)
  ├── FK cab_id              → cabs (PK: cab_id)
  │                              └── vehicle_id, company_name
  ├── FK pickup_location_id  → neighborhoods (PK: neighborhood_id)
  └── FK dropoff_location_id → neighborhoods (PK: neighborhood_id)
 
weather_records (PK: record_id)
  └── No direct FK — linked to trips by:
      trips.start_ts = weather_records.ts
```
 
### ER diagram for a visual overview of the schema: 
![queries/db_diagram.svg](queries/db_diagram.svg)

## Module 1 — Console log analysis
 
### Exercise 1 — Filter requests by IP range
 
**Objective:** Identify all requests from IPs with prefix `233.201` in December 2019 logs, without knowing the exact incident date.
 
**Command:**
```bash
grep -RE '(^|[^\.])233\.201' ~/logs/2019/12/
```
 
**Findings:**
```
233.201.188.154 - - [18/12/2019:21:46:01 +0000] "DELETE /events HTTP/1.1" 403 3971
233.201.182.9 - - [21/12/2019:21:56:20 +0000] "PATCH /users HTTP/1.1" 400 4118
```
 
---

### Exercise 2 — Classify HTTP 400 and 500 errors
 
**Objective:** Isolate all logs from 30/12/2019 containing 400 or 500 errors and separate them into dedicated files.
 
**Create directories:**
```bash
mkdir ~/bug1
mkdir ~/bug1/events
```
 
**Extract 30/12/2019 logs into `main.txt`:**
```bash
grep -R '30/12/2019' ~/logs/2019/12/ > ~/bug1/main.txt
```
 
**Classify by status code:**
```bash
grep ' 400 ' ~/bug1/main.txt > ~/bug1/events/400.txt
grep ' 500 ' ~/bug1/main.txt > ~/bug1/events/500.txt
```

**Resulting files:** [`bug1/events/400.txt`](scripts/bug1/events/400.txt) · [`bug1/events/500.txt`](scripts/bug1/events/500.txt)

---

## Module 2 — SQL queries for taxi database QA
 
### Exercise 1 — Unique vehicle count
 
**Objective:** Confirm the number of active vehicles in service. Team target: 10,550.
 
**Query:**
```sql
SELECT
    COUNT(DISTINCT vehicle_id)
FROM
    cabs;
```
 
**Result:** `5500` — the system operates at 52% of the planned fleet capacity.
 
---

### Exercise 2 — Companies with fewer than 100 vehicles
 
**Objective:** Identify under-capacity fleets using `GROUP BY` and `HAVING`.
 
**Query:**
```sql
SELECT
    company_name,
    COUNT(DISTINCT vehicle_id) AS cnt
FROM
    cabs
GROUP BY
    company_name
HAVING COUNT(DISTINCT vehicle_id) < 100;
```
 
**Result (51 rows):**
```
                 company_name                 | cnt
----------------------------------------------+-----
 0118 - 42111 Godfrey S.Awir                  |   1
 1085 - 72312 N and W Cab Co                  |   1
 1469 - 64126 Omar Jada                       |   1
 2092 - 61288 Sbeih company                   |   1
 2192 - 73487 Zeymane Corp                    |   1
 2241 - 44667 - Felman Corp, Manuel Alonso    |   1
 24 Seven Taxi                                |  67
 2733 - 74600 Benny Jona                      |   1
 2809 - 95474 C & D Cab Co Inc.               |   1
 2823 - 73307 Lee Express Inc                 |   1
 3011 - 66308 JBL Cab Inc.                    |   1
 3094 - 24059 G.L.B. Cab Co                   |   1
 3556 - 36214 RC Andrews Cab                  |   1
 3591 - 63480 Chuks Cab                       |   1
 3620 - 52292 David K. Cab Corp.              |   1
 3623 - 72222 Arrington Enterprises           |   1
 3721 - Santamaria Express, Alvaro Santamaria |   1
 4053 - 40193 Adwar H. Nikola                 |   1
 4615 - 83503 Tyrone Henderson                |   1
 4623 - 27290 Jay Kim                         |   1
 5 Star Taxi                                  |  14
 5006 - 39261 Salifu Bawa                     |   1
 5062 - 34841 Sam Mestas                      |   1
 5074 - 54002 Ahzmi Inc                       |   1
 5874 - 73628 Sergey Cab Corp.                |   1
 5997 - 65283 AW Services Inc.                |   1
 6057 - 24657 Richard Addo                    |   1
 6574 - Babylon Express Inc.                  |   1
 6742 - 83735 Tasha ride inc                  |   1
 6743 - 78771 Luhak Corp                      |   1
 American United                              |  55
 American United Taxi Affiliation             |   8
 Blue Diamond                                 |  85
 Checker Taxi                                 |  60
 Checker Taxi Affiliation                     |  81
 Chicago Independents                         |  69
 Chicago Medallion Leasing INC                |  53
 Chicago Medallion Management                 |  80
 Chicago Star Taxicab                         |   1
 Chicago Taxicab                              |  38
 Gold Coast Taxi                              |  20
 KOAM Taxi Association                        |  48
 Leonard Cab Co                               |   5
 Metro Group                                  |  20
 Metro Jet Taxi A                             |   8
 Norshore Cab                                 |  34
 Nova Taxi Affiliation Llc                    |  97
 Patriot Taxi Dba Peace Taxi Associat         |  89
 Service Taxi Association                     |  18
 Setare Inc                                   |   7
 Top Cab Affiliation                          |  49
(51 rows)
```

---

### Exercise 3 — Weather classification with CASE
 
**Objective:** Label each hour as `Good` or `Bad` based on weather conditions to validate the trip cost factor. Timeframe: `2017-11-05 00:00` to `2017-11-06 00:00`.
 
**Logic:** `Bad` when `description` contains `rain` or `storm`; otherwise `Good`.
 
**Query:**
```sql
SELECT
    ts,
    CASE
        WHEN description LIKE '%rain%' THEN 'Bad'
        WHEN description LIKE '%storm%' THEN 'Bad'
        ELSE 'Good'
    END AS weather_conditions
FROM
    weather_records
WHERE
    ts >= '2017-11-05 00:00:00' AND ts < '2017-11-06 00:00:00';
```
 
**Result (24 rows):**
```
         ts          | weather_conditions
---------------------+--------------------
 2017-11-05 00:00:00 | Good
 2017-11-05 01:00:00 | Bad
 2017-11-05 02:00:00 | Good
 2017-11-05 03:00:00 | Good
 2017-11-05 04:00:00 | Bad
 2017-11-05 05:00:00 | Bad
 2017-11-05 06:00:00 | Good
 2017-11-05 07:00:00 | Good
 2017-11-05 08:00:00 | Good
 2017-11-05 09:00:00 | Good
 2017-11-05 10:00:00 | Good
 2017-11-05 11:00:00 | Good
 2017-11-05 12:00:00 | Good
 2017-11-05 13:00:00 | Good
 2017-11-05 14:00:00 | Bad
 2017-11-05 15:00:00 | Good
 2017-11-05 16:00:00 | Bad
 2017-11-05 17:00:00 | Good
 2017-11-05 18:00:00 | Bad
 2017-11-05 19:00:00 | Bad
 2017-11-05 20:00:00 | Bad
 2017-11-05 21:00:00 | Good
 2017-11-05 22:00:00 | Good
 2017-11-05 23:00:00 | Good
(24 rows)
```
 
---

### Exercise 4 — Trips per company with LEFT JOIN
 
**Objective:** Audit the number of trips per company for November 15–16, 2017, after a software update caused reporting discrepancies in revenue.
 
**Query:**
```sql
SELECT
    c.company_name,
    COUNT(t.trip_id) AS trips_amount
FROM
    cabs c
LEFT JOIN trips t
    ON t.cab_id = c.cab_id
    AND t.start_ts >= '2017-11-15 00:00:00'
    AND t.start_ts < '2017-11-17 00:00:00'
GROUP BY
    c.company_name
ORDER BY
    trips_amount DESC;
```
 
**Result (65 rows):**
```
                 company_name                 | trips_amount
----------------------------------------------+--------------
 Flash Cab                                    |        19558
 Taxi Affiliation Services                    |        11422
 Medallion Leasin                             |        10367
 Yellow Cab                                   |         9888
 Taxi Affiliation Service Yellow              |         9299
 Chicago Carriage Cab Corp                    |         9181
 City Service                                 |         8448
 Sun Taxi                                     |         7701
 Star North Management LLC                    |         7455
 Blue Ribbon Taxi Association Inc.            |         5953
 Choice Taxi Association                      |         5015
 Globe Taxi                                   |         4383
 Dispatch Taxi Affiliation                    |         3355
 Nova Taxi Affiliation Llc                    |         3175
 Patriot Taxi Dba Peace Taxi Associat         |         2235
 Checker Taxi Affiliation                     |         2216
 Blue Diamond                                 |         2070
 Chicago Medallion Management                 |         1955
 24 Seven Taxi                                |         1775
 Chicago Medallion Leasing INC                |         1607
 Checker Taxi                                 |         1486
 American United                              |         1404
 Chicago Independents                         |         1296
 KOAM Taxi Association                        |         1259
 Chicago Taxicab                              |         1014
 Top Cab Affiliation                          |          978
 Gold Coast Taxi                              |          428
 Service Taxi Association                     |          402
 5 Star Taxi                                  |          310
 303 Taxi                                     |          250
 Setare Inc                                   |          230
 American United Taxi Affiliation             |          210
 Leonard Cab Co                               |          147
 Metro Jet Taxi A                             |          146
 Norshore Cab                                 |          127
 6742 - 83735 Tasha ride inc                  |           39
 3591 - 63480 Chuks Cab                       |           37
 1469 - 64126 Omar Jada                       |           36
 0118 - 42111 Godfrey S.Awir                  |           33
 6743 - 78771 Luhak Corp                      |           33
 6574 - Babylon Express Inc.                  |           31
 Chicago Star Taxicab                         |           29
 2809 - 95474 C & D Cab Co Inc.               |           29
 1085 - 72312 N and W Cab Co                  |           29
 2092 - 61288 Sbeih company                   |           27
 3011 - 66308 JBL Cab Inc.                    |           25
 4615 - 83503 Tyrone Henderson                |           21
 3620 - 52292 David K. Cab Corp.              |           21
 3623 - 72222 Arrington Enterprises           |           20
 5074 - 54002 Ahzmi Inc                       |           16
 2823 - 73307 Lee Express Inc                 |           15
 4623 - 27290 Jay Kim                         |           15
 5006 - 39261 Salifu Bawa                     |           14
 3721 - Santamaria Express, Alvaro Santamaria |           14
 2192 - 73487 Zeymane Corp                    |           14
 6057 - 24657 Richard Addo                    |           13
 5997 - 65283 AW Services Inc.                |           12
 Metro Group                                  |           11
 5062 - 34841 Sam Mestas                      |            8
 2733 - 74600 Benny Jona                      |            7
 4053 - 40193 Adwar H. Nikola                 |            7
 5874 - 73628 Sergey Cab Corp.                |            5
 2241 - 44667 - Felman Corp, Manuel Alonso    |            3
 3556 - 36214 RC Andrews Cab                  |            2
 3094 - 24059 G.L.B. Cab Co                   |            0
(65 rows)
```