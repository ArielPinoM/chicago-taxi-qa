-- exercise1_count_cabs.sql
-- Exercise 1 — Database
-- Objective: Count unique vehicles in the cabs table
-- Result obtained: 5500 (team target: 10550)

SELECT
    COUNT(DISTINCT vehicle_id)
FROM
    cabs;