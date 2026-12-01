USE AdventOfCode2026;
GO

SET STATISTICS IO, TIME OFF; SET NOCOUNT OFF;
GO

/* --- Day 1: Dusty Shed --- (https://adventofcode.com/2026/day/1): BEGIN */

DROP TABLE IF EXISTS input.day01;
GO

IF OBJECT_ID('input.day01', 'U') IS NULL
BEGIN

	CREATE TABLE input.day01 (
		ID INT NOT NULL
	);

	/*
	BULK INSERT input.day01 FROM '/var/aoc/sample_D01P1.txt';
	--*/ BULK INSERT input.day01 FROM '/var/aoc/input_D01P1.txt';
	
END;
GO

SET STATISTICS IO, TIME ON; SET NOCOUNT ON;
GO

WITH Summary
AS (
    SELECT ID,
        COUNT(1) AS Occurrences,
        ROW_NUMBER() OVER (ORDER BY COUNT(1)) AS rn,
        ROW_NUMBER() OVER (ORDER BY COUNT(1) DESC) AS rnDesc

    FROM input.day01
    GROUP BY ID
)
SELECT
    'response1' AS response,
    PRODUCT(S.ID) AS value

FROM Summary S
WHERE S.rn <= 3

UNION ALL

SELECT 'response2', PRODUCT(S.ID)
FROM Summary S
WHERE S.rnDesc <= 3;
GO

/* Day 1: END */
