USE AdventOfCode2026;
GO

SET STATISTICS IO, TIME OFF; SET NOCOUNT OFF;
GO

/* --- Day 6: Obscured Airfield --- (https://adventofcode.com/2026/day/6): BEGIN */

DROP TABLE IF EXISTS input.day06;
GO

IF OBJECT_ID('input.day06', 'U') IS NULL
BEGIN

	CREATE TABLE input.day06 (
		Line VARCHAR(100) NOT NULL
	);

	/*
	BULK INSERT input.day06 FROM '/var/aoc/sample_D06P1.txt';
	--*/ BULK INSERT input.day06 FROM '/var/aoc/input_D06P1.txt';
	
	--ALTER TABLE input.day06 ADD LineIndex INT NOT NULL IDENTITY(1, 1) CONSTRAINT PK_input_day06 PRIMARY KEY CLUSTERED;

END;
GO

CREATE OR ALTER PROCEDURE input.usp_day06_ReloadWirings
AS
BEGIN

	DROP TABLE IF EXISTS input.day06_wirings;

	WITH Wirings
	AS (
		SELECT
			--I.Line,
			CONVERT(INT, SUBSTRING(I.Line, 1, CHARINDEX('-', I.Line) - 1)) AS StartTile,
			--SUBSTRING(I.Line, CHARINDEX('-', I.Line) + 1, LEN(I.Line)) AS WiredTiles,
			CONVERT(INT, REPLACE(REPLACE(SS.value, CHAR(13), ''), CHAR(10), '')) AS EndTile

		FROM input.day06 I
		CROSS APPLY STRING_SPLIT(SUBSTRING(I.Line, CHARINDEX('-', I.Line) + 1, LEN(I.Line)), ',') SS
	)
	SELECT
		W.StartTile,
        W.EndTile

	INTO input.day06_wirings

	FROM Wirings W
	
	UNION
	
	SELECT
		W.EndTile,
		W.StartTile
	
	FROM Wirings W;

	ALTER TABLE input.day06_wirings ALTER COLUMN StartTile INT NOT NULL;
	ALTER TABLE input.day06_wirings ALTER COLUMN EndTile INT NOT NULL;

	ALTER TABLE input.day06_wirings ADD CONSTRAINT PK_day06_wirings PRIMARY KEY CLUSTERED (StartTile, EndTile);

END;
GO

EXEC input.usp_day06_ReloadWirings;
GO

--SELECT * FROM input.day06_wirings;
GO

SET STATISTICS IO, TIME ON; SET NOCOUNT ON;
GO

DECLARE @FullyConnectedTiles INT = 2;

WHILE @FullyConnectedTiles > 1
BEGIN

	DROP TABLE IF EXISTS #Wirings;

	SELECT
		W.StartTile,
		COUNT(1) AS ConnectedTiles
	
	INTO #Wirings

	FROM input.day06_wirings W
	GROUP BY W.StartTile;

	SELECT @FullyConnectedTiles = COUNT(1) FROM #Wirings WHERE ConnectedTiles = 4;

	DELETE I
	FROM #Wirings W
	INNER JOIN input.day06_wirings I ON W.StartTile IN (I.StartTile, I.EndTile)
	WHERE W.ConnectedTiles < 4;

END;
GO

SELECT StartTile AS response1 FROM #Wirings WHERE ConnectedTiles = 4;
GO

EXEC input.usp_day06_ReloadWirings;
GO

--SELECT * FROM input.day06_wirings;
GO

DROP TABLE IF EXISTS input.day06_distances;
GO

IF OBJECT_ID('input.day06_distances', 'U') IS NULL
BEGIN

	SELECT DISTINCT
		W.StartTile,
		W.StartTile AS EndTile,
		0 AS Distance

	INTO input.day06_distances

	FROM input.day06_wirings W
	WHERE W.StartTile IN (1, 2, 3);

END;
GO

DECLARE @Inserts INT = 1;

WHILE @Inserts > 0
BEGIN

	INSERT INTO input.day06_distances (StartTile, EndTile, Distance)
	SELECT DISTINCT
		D.StartTile,
		W.EndTile,
		D.Distance + 1

	FROM input.day06_distances D
	INNER JOIN input.day06_wirings W ON D.EndTile = W.StartTile
	LEFT JOIN input.day06_distances DD ON DD.StartTile = D.StartTile AND DD.EndTile = W.EndTile
	WHERE DD.Distance IS NULL;
	
	SET @Inserts = @@ROWCOUNT;

END;
GO

--SELECT * FROM input.day06_distances ORDER BY StartTile, EndTile;
GO

--SELECT * FROM input.day06_distances WHERE EndTile IN (SELECT CASE WHEN EXISTS (SELECT * FROM input.day06_wirings WHERE StartTile = 2026) THEN 2026 ELSE 7 END);
GO

-- Input
WITH SampleTiles
AS (
	SELECT
		1 AS StartTile,
		11 AS CoordX,
		20 AS CoordY

	UNION ALL SELECT 2, 10, 22
	UNION ALL SELECT 3, 12, 20
	UNION ALL SELECT 7, NULL, NULL
),
InputTiles
AS (
	SELECT
		1 AS StartTile,
		47 AS CoordX,
		30 AS CoordY

	UNION ALL SELECT 2, 29, 59
	UNION ALL SELECT 3, 56, 35
	UNION ALL SELECT 2026, NULL, NULL
),
Tiles
AS (
	SELECT
		StartTile,
        CoordX,
        CoordY

	FROM SampleTiles
	WHERE NOT EXISTS (SELECT StartTile FROM input.day06_distances WHERE EndTile = 2026)

	UNION ALL SELECT * FROM InputTiles WHERE EXISTS (SELECT StartTile FROM input.day06_distances WHERE EndTile = 2026)
),
Distances
AS (
	SELECT
		D.StartTile,
        D.EndTile,
        D.Distance AS Distance,
        T.CoordX,
        T.CoordY
	
	FROM input.day06_distances D
	INNER JOIN Tiles T ON T.StartTile = D.StartTile
	WHERE EXISTS (SELECT T.StartTile FROM Tiles T WHERE T.StartTile = D.EndTile AND T.CoordX IS NULL)
),
Coordinates
AS (
	SELECT
		x.value AS X,
		y.value AS Y

	FROM GENERATE_SERIES(1, 100) x
	CROSS APPLY GENERATE_SERIES(1, 100) y
)
/* -- Comment this line to see the spatial results
SELECT
	CONCAT('Point ', T.StartTile) AS Tile,
    T.CoordX,
    T.CoordY,
    geometry::Point(T.CoordX, T.CoordY, 0).STBuffer(0.2) AS Shape

FROM Tiles T
WHERE T.CoordX IS NOT NULL

UNION ALL

SELECT
	'Candidate for point 1',
	C.X,
	C.Y,
	geometry::Point(C.X, C.Y, 0).STBuffer(0.1)

FROM Coordinates C
INNER JOIN Distances D1 ON ABS(C.X - D1.CoordX) + ABS(C.Y - D1.CoordY) = D1.Distance
	AND D1.StartTile = 1

UNION ALL

SELECT
	'Candidate for point 2',
	C.X,
	C.Y,
	geometry::Point(C.X, C.Y, 0).STBuffer(0.1)

FROM Coordinates C
INNER JOIN Distances D2 ON ABS(C.X - D2.CoordX) + ABS(C.Y - D2.CoordY) = D2.Distance
	AND D2.StartTile = 2

UNION ALL

SELECT
	'Candidate for point 3',
	C.X,
	C.Y,
	geometry::Point(C.X, C.Y, 0).STBuffer(0.1)

FROM Coordinates C
INNER JOIN Distances D3 ON ABS(C.X - D3.CoordX) + ABS(C.Y - D3.CoordY) = D3.Distance
	AND D3.StartTile = 3;
GO
--*/ SELECT CONCAT(C.X, ',', C.Y) AS response2 FROM Coordinates C INNER JOIN Distances D1 ON ABS(C.X - D1.CoordX) + ABS(C.Y - D1.CoordY) = D1.Distance AND D1.StartTile = 1 INNER JOIN Distances D2 ON ABS(C.X - D2.CoordX) + ABS(C.Y - D2.CoordY) = D2.Distance AND D2.StartTile = 2 INNER JOIN Distances D3 ON ABS(C.X - D3.CoordX) + ABS(C.Y - D3.CoordY) = D3.Distance AND D3.StartTile = 3;
GO
