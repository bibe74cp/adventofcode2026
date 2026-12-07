USE AdventOfCode2026;
GO

SET STATISTICS IO, TIME OFF; SET NOCOUNT OFF;
GO

/* --- Day 6: Obscured Airfield --- (https://adventofcode.com/2026/day/6): BEGIN */

DROP TABLE IF EXISTS input.day06; DROP TABLE IF EXISTS input.day06_specialtiles;
GO

IF OBJECT_ID('input.day06', 'U') IS NULL
BEGIN

	CREATE TABLE input.day06 (
		Line VARCHAR(100) NOT NULL
	);

	CREATE TABLE input.day06_specialtiles (
		Tile INT NOT NULL CONSTRAINT PK_input_day06_specialtiles PRIMARY KEY CLUSTERED,
		CoordX VARCHAR(10) NULL,
		CoordY VARCHAR(10) NULL
	);

	/*
	BULK INSERT input.day06 FROM '/var/aoc/sample_D06P1.txt'; BULK INSERT input.day06_specialtiles FROM '/var/aoc/sample_D06P2.txt';
	--*/ BULK INSERT input.day06 FROM '/var/aoc/input_D06P1.txt'; BULK INSERT input.day06_specialtiles FROM '/var/aoc/input_D06P2.txt';
	--BULK INSERT input.day06 FROM '/var/aoc/input_D06P1_luca.txt'; BULK INSERT input.day06_specialtiles FROM '/var/aoc/input_D06P2.txt';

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
			CONVERT(INT, SS.value) AS EndTile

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

	ALTER TABLE input.day06_wirings ADD CONSTRAINT PK_input_day06_wirings PRIMARY KEY CLUSTERED (StartTile, EndTile);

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

	ALTER TABLE input.day06_distances ADD CONSTRAINT PK_input_day06_distances PRIMARY KEY CLUSTERED (StartTile, EndTile);

END;
GO

DECLARE @Inserts INT = 1,
	@Distance INT = 0;

WHILE @Inserts > 0
BEGIN

	INSERT INTO input.day06_distances (StartTile, EndTile, Distance)
	SELECT DISTINCT
		D.StartTile,
		W.EndTile,
		D.Distance + 1

	FROM input.day06_distances D
	INNER JOIN input.day06_wirings W ON D.EndTile = W.StartTile
	WHERE D.Distance = @Distance
		AND NOT EXISTS (SELECT DD.StartTile FROM input.day06_distances DD WHERE DD.StartTile = D.StartTile AND DD.EndTile = W.EndTile);
	
	SET @Inserts = @@ROWCOUNT;
	SET @Distance = @Distance + 1;

END;
GO

--SELECT * FROM input.day06_distances ORDER BY StartTile, EndTile;
GO

--SELECT * FROM input.day06_distances WHERE EndTile IN (SELECT CASE WHEN EXISTS (SELECT * FROM input.day06_wirings WHERE StartTile = 2026) THEN 2026 ELSE 7 END);
GO

WITH SpecialTiles
AS (
	SELECT
		ST.Tile AS StartTile,
        TRY_CONVERT(INT, ST.CoordX) AS CoordX,
        TRY_CONVERT(INT, ST.CoordY) AS CoordY,
		D.Distance

	FROM input.day06_specialtiles ST
	INNER JOIN input.day06_distances D ON D.StartTile = ST.Tile
	WHERE ST.CoordX <> '?'
		AND D.EndTile IN (SELECT Tile FROM input.day06_specialtiles WHERE CoordX = '?')
),
Directions
AS (
	SELECT
		1 AS Multiplier
	
	UNION SELECT -1
),
Candidates
AS (
	SELECT DISTINCT
		ST.StartTile,
		--ST.Distance,
		--ST.CoordX,
        ST.CoordX + DX.Multiplier * GS.value AS X,
        ST.CoordY + DY.Multiplier * ABS(ST.Distance - GS.value) AS Y

	FROM SpecialTiles ST
	CROSS JOIN Directions DX
	CROSS JOIN Directions DY
	CROSS APPLY GENERATE_SERIES(0, ST.Distance) GS
	WHERE ISNUMERIC(ST.CoordX) = 1
),
CandidatesCount
AS (
	SELECT
		C.X,
		C.Y,
		CONCAT(C.X, ',', C.Y) AS Coords,
		COUNT(1) AS Occurrences

	FROM Candidates C
	GROUP BY C.X,
		C.Y
)
/* -- Comment this line to show all points
SELECT
	ST.CoordX AS X,
	ST.CoordY AS Y,
	geometry::Point(ST.CoordX, ST.CoordY, 0).STBuffer(0.1)

FROM SpecialTiles ST
WHERE ISNUMERIC(ST.CoordX) = 1

UNION ALL

SELECT
    CC.X,
    CC.Y,
	geometry::Point(CC.X, CC.Y, 0).STBuffer(0.3 * CC.Occurrences)

FROM CandidatesCount CC;
GO
--*/ SELECT CC.Coords AS response2 FROM CandidatesCount CC WHERE CC.Occurrences = 3;
GO

/*
44	35	-> NO
45	36	-> YES
46	37	-> NO
47	38	-> NO
*/

/* Fancier visualization

CREATE OR ALTER FUNCTION input.ufn_day06_MakeStar
(
    @X           float,
    @Y           float,
    @OuterRadius float,
    @InnerRadius float = NULL
)
RETURNS geometry
AS
BEGIN
    -- Inner radius defaults to a visually pleasing ratio
    SET @InnerRadius = ISNULL(@InnerRadius, @OuterRadius * 0.4);

    DECLARE @Wkt nvarchar(max);

    ;WITH Vertices AS
    (
        SELECT
            N = 0,
            Angle = -PI() / 2.0,
            Radius = @OuterRadius

        UNION ALL

        SELECT
            N + 1,
            -PI() / 2.0 + (N + 1) * PI() / 5.0,
            CASE WHEN (N + 1) % 2 = 0
                 THEN @OuterRadius
                 ELSE @InnerRadius
            END
        FROM Vertices
        WHERE N < 9
    )
    SELECT @Wkt =
        N'POLYGON((' +
        STRING_AGG(
            CONCAT(
                CAST(@X + Radius * COS(Angle) AS varchar(50)),
                ' ',
                CAST(@Y + Radius * SIN(Angle) AS varchar(50))
            ),
            ','
        ) WITHIN GROUP (ORDER BY N)
        + ','
        + CONCAT(
            CAST(@X + @OuterRadius * COS(-PI()/2.0) AS varchar(50)),
            ' ',
            CAST(@Y + @OuterRadius * SIN(-PI()/2.0) AS varchar(50))
        )
        + '))'
    FROM Vertices
    OPTION (MAXRECURSION 10);

    RETURN geometry::STGeomFromText(@Wkt, 0);
END;
GO

WITH SpecialTiles
AS (
	SELECT
		ST.Tile AS StartTile,
        TRY_CONVERT(INT, ST.CoordX) AS CoordX,
        TRY_CONVERT(INT, ST.CoordY) AS CoordY,
		D.Distance

	FROM input.day06_specialtiles ST
	INNER JOIN input.day06_distances D ON D.StartTile = ST.Tile
	WHERE ST.CoordX <> '?'
		AND D.EndTile IN (SELECT Tile FROM input.day06_specialtiles WHERE CoordX = '?')
),
Directions
AS (
	SELECT
		1 AS Multiplier
	
	UNION SELECT -1
),
Candidates
AS (
	SELECT DISTINCT
		ST.StartTile,
		--ST.Distance,
		--ST.CoordX,
        ST.CoordX + DX.Multiplier * GS.value AS X,
        ST.CoordY + DY.Multiplier * ABS(ST.Distance - GS.value) AS Y

	FROM SpecialTiles ST
	CROSS JOIN Directions DX
	CROSS JOIN Directions DY
	CROSS APPLY GENERATE_SERIES(0, ST.Distance) GS
	WHERE ISNUMERIC(ST.CoordX) = 1
), CandidatesCount
AS (
	SELECT
		C.X,
		C.Y,
		CONCAT(C.X, ',', C.Y) AS Coords,
		COUNT(1) AS Occurrences
	FROM Candidates C
	GROUP BY C.X,
		C.Y
)
SELECT
	ST.CoordX AS X,
	ST.CoordY AS Y,
	geometry::Point(ST.CoordX, ST.CoordY, 0).STBuffer(0.1)

FROM SpecialTiles ST
WHERE ISNUMERIC(ST.CoordX) = 1

UNION ALL

SELECT
	ST.CoordX AS X,
	ST.CoordY AS Y,
	input.ufn_day06_MakeStar(ST.CoordX, ST.CoordY, 2, NULL)

FROM SpecialTiles ST
WHERE ISNUMERIC(ST.CoordX) = 1

UNION ALL

SELECT
    CC.X,
    CC.Y,
	CASE
	  WHEN CC.Occurrences = 3 THEN input.ufn_day06_MakeStar(CC.X, CC.Y, 1, NULL)
	  ELSE geometry::Point(CC.X, CC.Y, 0).STBuffer(0.3 * CC.Occurrences)
	END

FROM CandidatesCount CC;
GO

*/
