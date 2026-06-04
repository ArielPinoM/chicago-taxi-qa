-- exercise3_weather_case.sql
-- Exercise 3 — Database
-- Objective: Classify weather conditions to validate the cost coefficient
-- Bad → description contains 'rain' or 'storm' → coefficient 2
-- Good → any other condition                     → coefficient 1
-- Period: 2017-11-05 00:00 to 2017-11-06 00:00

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