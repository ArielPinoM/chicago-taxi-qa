-- exercise4_trips_join.sql
-- Exercise 4 — Database
-- Objective: Audit trips per company for November 15–16, 2017
-- Context: revenue reporting discrepancy after a software update
-- Technique: LEFT JOIN — includes companies with 0 trips in the period
-- Result: 65 companies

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