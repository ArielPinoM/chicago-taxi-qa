-- exercise2_companies.sql
-- Exercise 2 — Database
-- Objective: List companies with fewer than 100 unique vehicles
-- Key operator: HAVING (filters on aggregate functions)
-- Result: 51 companies

SELECT
    company_name,
    COUNT(DISTINCT vehicle_id) AS cnt
FROM
    cabs
GROUP BY
    company_name
HAVING COUNT(DISTINCT vehicle_id) < 100;