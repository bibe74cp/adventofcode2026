USE AdventOfCode2026;
GO

SET STATISTICS IO, TIME OFF; SET NOCOUNT OFF;
GO

/* --- Day 9: Peaceful Parlor --- (https://adventofcode.com/2026/day/9): BEGIN */

DROP TABLE IF EXISTS input.day09;
GO

IF OBJECT_ID('input.day09', 'U') IS NULL
BEGIN

    CREATE TABLE input.day09 (
        Line VARCHAR(150) NOT NULL
    );

    /*
    BULK INSERT input.day09 FROM '/var/aoc/sample_D09P1.txt';
    --*/ BULK INSERT input.day09 FROM '/var/aoc/input_D09P1.txt';

    ALTER TABLE input.day09 ADD LineIndex INT NOT NULL IDENTITY (1, 1);

END;
GO

--SELECT * FROM input.day09;
GO

DROP TABLE IF EXISTS input.day09_traces;
GO

IF OBJECT_ID('input.day09_traces', 'U') IS NULL
BEGIN

    CREATE TABLE input.day09_traces (
        Line INT NOT NULL,
        Col INT NOT NULL,
        Trace CHAR(1) NOT NULL,

        CONSTRAINT PK_input_day09_traces PRIMARY KEY CLUSTERED (Line, Col)
    );

END;
GO

TRUNCATE TABLE input.day09_traces;
GO

DECLARE @Lines INT,
    @Cols INT;

SELECT
    @Lines = MIN(LEN(I.Line)),
    @Cols = COUNT(1)

FROM input.day09 I;

--SELECT @Lines, @Cols;

INSERT INTO input.day09_traces
(
    Line,
    Col,
    Trace
)
SELECT
    L.value AS Line,
    C.value AS Col,
    SUBSTRING(I.Line, C.value, 1) AS Trace

FROM GENERATE_SERIES(1, @Lines) L
CROSS APPLY GENERATE_SERIES(1, @Cols) C
INNER JOIN input.day09 I ON I.LineIndex = L.value;
GO

DECLARE @Solves INT = 1;

WHILE @Solves > 0
BEGIN

    WITH Surroundings
    AS (
        SELECT
            T.Line,
            T.Col,
            T.Trace,
            COALESCE(TN.Trace, '#') AS TraceNorth,
            COALESCE(TE.Trace, '#') AS TraceEast,
            COALESCE(TS.Trace, '#') AS TraceSouth,
            COALESCE(TW.Trace, '#') AS TraceWest,
            CONCAT(COALESCE(TN.Trace, '#'), COALESCE(TE.Trace, '#'), COALESCE(TS.Trace, '#'), COALESCE(TW.Trace, '#')) AS Surroundings

        FROM input.day09_traces T
        LEFT JOIN input.day09_traces TN ON TN.Col = T.Col AND TN.Line = T.Line - 1
        LEFT JOIN input.day09_traces TE ON TE.Col = T.Col + 1 AND TE.Line = T.Line
        LEFT JOIN input.day09_traces TS ON TS.Col = T.Col AND TS.Line = T.Line + 1
        LEFT JOIN input.day09_traces TW ON TW.Col = T.Col - 1 AND TW.Line = T.Line
        WHERE T.Trace = '.'
    ),
    SolvableTraces
    AS (
        SELECT
            S.Line,
            S.Col,
            S.Trace,
            S.TraceNorth,
            S.TraceEast,
            S.TraceSouth,
            S.TraceWest,
            S.Surroundings,
            CASE WHEN S.TraceNorth IN ('F', '|', '7', '.') THEN 1 ELSE 0 END
                + CASE WHEN S.TraceEast IN ('7', '-', 'J', '.') THEN 1 ELSE 0 END
                + CASE WHEN S.TraceSouth IN ('L', '|', 'J', '.') THEN 1 ELSE 0 END
                + CASE WHEN S.TraceWest IN ('L', '-', 'F', '.') THEN 1 ELSE 0 END AS Connections

        FROM Surroundings S
    )
    /*
    SELECT
        ST.Line,
        ST.Col,
        ST.Trace,
        ST.TraceNorth,
        ST.TraceEast,
        ST.TraceSouth,
        ST.TraceWest,
        'Trace_NEW' = 
    --*/ UPDATE T SET T.Trace = 
        CASE
          WHEN ST.TraceNorth IN ('F', '|', '7', '.') AND ST.TraceEast IN ('7', '-', 'J', '.') THEN 'L'
          WHEN ST.TraceNorth IN ('F', '|', '7', '.') AND ST.TraceSouth IN ('L', '|', 'J', '.') THEN '|'
          WHEN ST.TraceNorth IN ('F', '|', '7', '.') AND ST.TraceWest IN ('L', '-', 'F', '.') THEN 'J'
          WHEN ST.TraceEast IN ('7', '-', 'J', '.') AND ST.TraceSouth IN ('L', '|', 'J', '.') THEN 'F'
          WHEN ST.TraceEast IN ('7', '-', 'J', '.') AND ST.TraceWest IN ('L', '-', 'F', '.') THEN '-'
          WHEN ST.TraceSouth IN ('L', '|', 'J', '.') AND ST.TraceWest IN ('L', '-', 'F', '.') THEN '7'
          ELSE ST.Trace
        END

    FROM SolvableTraces ST
    INNER JOIN input.day09_traces T ON T.Line = ST.Line AND T.Col = ST.Col
    WHERE ST.Connections = 2;

    SET @Solves = @@ROWCOUNT;

    WITH Surroundings
    AS (
        SELECT
            T.Line,
            T.Col,
            T.Trace,
            COALESCE(TN.Trace, '#') AS TraceNorth,
            COALESCE(TE.Trace, '#') AS TraceEast,
            COALESCE(TS.Trace, '#') AS TraceSouth,
            COALESCE(TW.Trace, '#') AS TraceWest,
            CONCAT(COALESCE(TN.Trace, '#'), COALESCE(TE.Trace, '#'), COALESCE(TS.Trace, '#'), COALESCE(TW.Trace, '#')) AS Surroundings

        FROM input.day09_traces T
        LEFT JOIN input.day09_traces TN ON TN.Col = T.Col AND TN.Line = T.Line - 1
        LEFT JOIN input.day09_traces TE ON TE.Col = T.Col + 1 AND TE.Line = T.Line
        LEFT JOIN input.day09_traces TS ON TS.Col = T.Col AND TS.Line = T.Line + 1
        LEFT JOIN input.day09_traces TW ON TW.Col = T.Col - 1 AND TW.Line = T.Line
        WHERE T.Trace = '.'
    ),
    SolvableTraces
    AS (
        SELECT
            S.Line,
            S.Col,
            S.Trace,
            S.TraceNorth,
            S.TraceEast,
            S.TraceSouth,
            S.TraceWest,
            S.Surroundings,
            CASE WHEN S.TraceNorth IN ('F', '|', '7') THEN 1 ELSE 0 END
                + CASE WHEN S.TraceEast IN ('7', '-', 'J') THEN 1 ELSE 0 END
                + CASE WHEN S.TraceSouth IN ('L', '|', 'J') THEN 1 ELSE 0 END
                + CASE WHEN S.TraceWest IN ('L', '-', 'F') THEN 1 ELSE 0 END AS Connections

        FROM Surroundings S
    )
    /*
    SELECT
        ST.Line,
        ST.Col,
        ST.Trace,
        ST.TraceNorth,
        ST.TraceEast,
        ST.TraceSouth,
        ST.TraceWest,
        'Trace_NEW' = 
    --*/ UPDATE T SET T.Trace = 
        CASE
          WHEN ST.TraceNorth IN ('F', '|', '7') AND ST.TraceEast IN ('7', '-', 'J') THEN 'L'
          WHEN ST.TraceNorth IN ('F', '|', '7') AND ST.TraceSouth IN ('L', '|', 'J') THEN '|'
          WHEN ST.TraceNorth IN ('F', '|', '7') AND ST.TraceWest IN ('L', '-', 'F') THEN 'J'
          WHEN ST.TraceEast IN ('7', '-', 'J') AND ST.TraceSouth IN ('L', '|', 'J') THEN 'F'
          WHEN ST.TraceEast IN ('7', '-', 'J') AND ST.TraceWest IN ('L', '-', 'F') THEN '-'
          WHEN ST.TraceSouth IN ('L', '|', 'J') AND ST.TraceWest IN ('L', '-', 'F') THEN '7'
          ELSE ST.Trace
        END

    FROM SolvableTraces ST
    INNER JOIN input.day09_traces T ON T.Line = ST.Line AND T.Col = ST.Col
    WHERE ST.Connections = 2;

    SET @Solves += @@ROWCOUNT;

END;
GO

/*
WITH Lines
AS (
    SELECT DISTINCT
        T.Line

    FROM input.day09_traces T
)
SELECT
    L.Line,
    STRING_AGG(T.Trace, '') WITHIN GROUP (ORDER BY T.Col) AS LineContent

FROM Lines L
INNER JOIN input.day09_traces T ON T.Line = L.Line
GROUP BY L.Line
ORDER BY L.Line;
GO
*/

WITH PrintTimes
AS (
    SELECT
        '|' AS Trace,
        CONVERT(BIGINT, 2) AS Microseconds

    UNION ALL SELECT '-', 3
    UNION ALL SELECT 'F', 5
    UNION ALL SELECT '7', 7
    UNION ALL SELECT 'L', 11
    UNION ALL SELECT 'J', 13
)
SELECT
    SUM(PT.Microseconds * (1 + T.Line - 1 + 1000 * (T.Col - 1))) AS response1

FROM input.day09_traces T
INNER JOIN PrintTimes PT ON PT.Trace = T.Trace;
GO
