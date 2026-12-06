USE AdventOfCode2026;
GO

SET STATISTICS IO, TIME OFF; SET NOCOUNT OFF;
GO

/* --- Day 3: Foggy Forest --- (https://adventofcode.com/2026/day/3): BEGIN */

DROP TABLE IF EXISTS input.day03;
GO

IF OBJECT_ID('input.day03', 'U') IS NULL
BEGIN

	CREATE TABLE input.day03 (
		Line VARCHAR(MAX) NOT NULL
	);

	/*
	BULK INSERT input.day03 FROM '/var/aoc/sample_D03P1.txt';
	--*/ BULK INSERT input.day03 FROM '/var/aoc/input_D03P1.txt';
	
END;
GO

DROP TABLE IF EXISTS input.day03_lines;
GO

SELECT
	ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS RowNum,
	I.Line

INTO input.day03_lines
FROM input.day03 I;
GO

ALTER TABLE input.day03_lines ALTER COLUMN RowNum INT NOT NULL;
GO
ALTER TABLE input.day03_lines ADD CONSTRAINT PK_input_day03_lines PRIMARY KEY CLUSTERED (RowNum);
GO

DROP TABLE IF EXISTS input.day03_map;
GO

DECLARE @Rows INT,
	@Cols INT;

SELECT
	@Rows = COUNT(1),
	@Cols = MIN(LEN(L.Line))

FROM input.day03_lines L;

--SELECT @Rows, @Cols;

SELECT
	L.RowNum,
	--I.Line,
	C.value AS ColNum,
	SUBSTRING(L.Line, C.value, 1) AS Content

INTO input.day03_map

FROM input.day03_lines L
CROSS APPLY GENERATE_SERIES(1, @Cols) C
WHERE SUBSTRING(L.Line, C.value, 1) = '#'
ORDER BY L.RowNum,
	ColNum;

ALTER TABLE input.day03_map ALTER COLUMN RowNum INT NOT NULL;
ALTER TABLE input.day03_map ALTER COLUMN ColNum INT NOT NULL;
ALTER TABLE input.day03_map ADD CONSTRAINT PK_input_day03_map PRIMARY KEY CLUSTERED (RowNum, ColNum);
GO

--SELECT * FROM input.day03_map;

SET STATISTICS IO, TIME ON; SET NOCOUNT ON;

/*
SELECT
	--UL.RowNum,
	--UL.ColNum,
	--UR.RowNum,
	--UR.ColNum,
	--LL.RowNum,
	--LL.ColNum,
	--LR.RowNum,
	--LR.ColNum,
	--UR.ColNum - UL.ColNum AS Base,
	--LL.RowNum - UL.RowNum AS Height,
	COUNT(1) AS response1

FROM input.day03_map UL -- UL: Upper-left corner
INNER JOIN input.day03_map UR ON UR.RowNum = UL.RowNum AND UR.ColNum > UL.ColNum -- UR: Upper-right corner
INNER JOIN input.day03_map LL ON LL.RowNum = UL.RowNum + UR.ColNum - UL.ColNum AND LL.ColNum = UL.ColNum -- LL: Lower-left corner
INNER JOIN input.day03_map LR ON LR.RowNum = LL.RowNum AND LR.ColNum = UR.ColNum -- LR: Lower-right corner
GO
*/

SELECT
	CONVERT(INT, 0.5 * SUM(CASE WHEN UL.RowNum = UR.RowNum THEN 1 ELSE NULL END)) AS response1,
	CONVERT(INT, 0.25 * COUNT(1)) AS response2

FROM input.day03_map UL -- UL: Upper-left corner
CROSS JOIN input.day03_map UR -- UR: Upper-right corner
INNER JOIN input.day03_map LL ON LL.RowNum = UL.RowNum + UR.ColNum - UL.ColNum AND LL.ColNum = UL.ColNum - UR.RowNum + UL.RowNum -- LL: Lower-left corner
INNER JOIN input.day03_map LR ON LR.RowNum = LL.RowNum + UR.RowNum - UL.RowNum AND LR.ColNum = LL.ColNum + UR.ColNum - UL.ColNum -- LR: Lower-right corner
WHERE NOT (UR.RowNum = UL.RowNum AND UR.ColNum = UL.ColNum);
GO
