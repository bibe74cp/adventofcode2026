USE AdventOfCode2026;
GO

SET STATISTICS IO, TIME OFF; SET NOCOUNT OFF;
GO

/* --- Day 4: Perilous Pier --- (https://adventofcode.com/2026/day/4): BEGIN */

DROP TABLE IF EXISTS input.day04;
GO

IF OBJECT_ID('input.day04', 'U') IS NULL
BEGIN

	CREATE TABLE input.day04 (
		Line VARCHAR(100) NOT NULL
	);

	/*
	BULK INSERT input.day04 FROM '/var/aoc/sample_D04P1.txt';
	--*/ BULK INSERT input.day04 FROM '/var/aoc/input_D04P1.txt';
	
	ALTER TABLE input.day04 ADD LineIndex INT NOT NULL IDENTITY(1, 1) CONSTRAINT PK_input_day04 PRIMARY KEY CLUSTERED;

END;
GO

DROP TABLE IF EXISTS input.day04_steps;
GO

IF OBJECT_ID('input.day04_steps', 'U') IS NULL
BEGIN

	CREATE TABLE input.day04_steps (
		LineIndex INT NOT NULL,
		ChunkLength INT NOT NULL,
		Position INT NOT NULL,
		PositionIndex INT NOT NULL,
		Color CHAR(1) NOT NULL,

		CONSTRAINT PK_day04_steps PRIMARY KEY CLUSTERED (LineIndex, ChunkLength, Position)
	);

END;
GO

/* declare variables */
DECLARE @maxLength INT,
	@chunkLength INT;

SELECT @maxLength = MAX(LEN(Line)) FROM input.day04;

TRUNCATE TABLE input.day04_steps;

INSERT INTO input.day04_steps
(
	LineIndex,
	ChunkLength,
	Position,
	PositionIndex,
	Color
)
SELECT
	I.LineIndex,
	L.value,
	GS.value AS Position,
	GS.value % L.value AS PositionIndex,
	SUBSTRING(I.Line, GS.value, 1) AS Color

FROM input.day04 I
CROSS APPLY GENERATE_SERIES(1, @maxLength) L
CROSS APPLY GENERATE_SERIES(1, CONVERT(INT, LEN(I.Line))) GS;
GO

SET STATISTICS IO, TIME ON; SET NOCOUNT ON;

WITH MinChunks
AS (
	SELECT
		SSS.LineIndex,
		MIN(SSS.ChunkLength) AS MinChunk

	FROM (
		SELECT
			SS.LineIndex,
			SS.ChunkLength

		FROM (
			SELECT
				S.LineIndex,
				S.ChunkLength,
				S.PositionIndex,
				COUNT(DISTINCT S.Color) AS ColorCount

			FROM input.day04_steps S
			WHERE S.Color <> '?'
			GROUP BY S.LineIndex,
				S.ChunkLength,
				S.PositionIndex
		) SS
		GROUP BY SS.LineIndex,
			SS.ChunkLength
		HAVING MAX(SS.ColorCount) = 1

	) SSS
	GROUP BY SSS.LineIndex
)
SELECT
	SUM(COALESCE(MC.MinChunk, 1)) AS response1

FROM input.day04 I
LEFT JOIN MinChunks MC ON MC.LineIndex = I.LineIndex;
GO

/* declare variables */
DECLARE @maxLength INT,
	@chunkLength INT,
	@fullBarcode VARCHAR(MAX),
	@minSteps INT;

SELECT @fullBarcode = STRING_AGG(CAST(Line AS VARCHAR(MAX)), '') FROM input.day04;

SELECT @maxLength = LEN(@fullBarcode);

DECLARE pathCursor CURSOR FAST_FORWARD READ_ONLY FOR SELECT GS.value FROM GENERATE_SERIES(1, @maxLength) GS;

OPEN pathCursor

FETCH NEXT FROM pathCursor INTO @chunkLength

WHILE @@FETCH_STATUS = 0
BEGIN
	SELECT @minSteps = MAX(T.ColorCount)
	FROM (
		SELECT
			S.PositionIndex,
			COUNT(DISTINCT S.Color) AS ColorCount

		FROM (
			SELECT
				GS.value AS Position,
				GS.value % @chunkLength AS PositionIndex,
				SUBSTRING(@fullBarcode, GS.value, 1) AS Color

			FROM GENERATE_SERIES(1, CONVERT(INT, LEN(@fullBarcode))) GS
		) S
		WHERE S.Color <> '?'
		GROUP BY S.PositionIndex
	) T;

	IF @minSteps = 1
	BEGIN
		SELECT @chunkLength AS response2;

		BREAK;
	END;

    FETCH NEXT FROM pathCursor INTO @chunkLength
END

CLOSE pathCursor
DEALLOCATE pathCursor;
GO

/* Tries to avoid cursor in response2

WITH FullBarcode
AS (
	SELECT
		STRING_AGG(CAST(Line AS VARCHAR(MAX)), '') WITHIN GROUP (ORDER BY LineIndex) AS FullBarcode,
		CONVERT(INT, LEN(STRING_AGG(CAST(Line AS VARCHAR(MAX)), '') WITHIN GROUP (ORDER BY LineIndex))) AS FullBarcodeLength
	
	FROM input.day04
),
GenerateSeries
AS (
	SELECT
		FB.FullBarcode,
		GS.value

	FROM FullBarcode FB
	CROSS APPLY GENERATE_SERIES(1, FB.FullBarcodeLength) GS
)
SELECT TOP (1)
	GS1.value AS response2

FROM FullBarcode FB
CROSS APPLY GenerateSeries GS1
CROSS APPLY (
	SELECT
		S.PositionIndex,
		COUNT(DISTINCT S.Color) AS ColorCount

	FROM (
		SELECT
			GS2.value AS Position,
			GS2.value % GS1.value AS PositionIndex,
			SUBSTRING(GS2.FullBarcode, GS2.value, 1) AS Color

		FROM GenerateSeries GS2
	) S
	WHERE S.Color <> '?'
	GROUP BY S.PositionIndex
) T
GROUP BY GS1.value
HAVING MAX(T.ColorCount) = 1
ORDER BY GS1.value;
GO

WITH Barcode AS (
    SELECT STRING_AGG(CAST(Line AS VARCHAR(MAX)), '') AS Value
    FROM input.day04
),
Chars AS (
    SELECT
        GS.value AS Position,
        SUBSTRING(B.Value, GS.value, 1) AS Color

    FROM Barcode B
    CROSS APPLY GENERATE_SERIES(1, CONVERT(INT, LEN(B.Value))) GS
)
SELECT TOP (1)
    Period.value AS response2

FROM Barcode B
CROSS APPLY GENERATE_SERIES(1, CONVERT(INT, LEN(B.Value))) Period
WHERE NOT EXISTS (
    SELECT 1
    FROM Chars C
    WHERE C.Color <> '?'
    GROUP BY C.Position % Period.value
    HAVING COUNT(DISTINCT C.Color) > 1
)
ORDER BY Period.value;
GO
*/
