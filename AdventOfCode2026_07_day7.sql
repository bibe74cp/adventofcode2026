USE AdventOfCode2026;
GO

SET STATISTICS IO, TIME OFF; SET NOCOUNT OFF;
GO

/* --- Day 7: Lava Flows --- (https://adventofcode.com/2026/day/7): BEGIN */

DROP TABLE IF EXISTS input.day07;
GO

IF OBJECT_ID('input.day07', 'U') IS NULL
BEGIN

    CREATE TABLE input.day07 (
        Line VARCHAR(100) NOT NULL
    );

    /*
    BULK INSERT input.day07 FROM '/var/aoc/sample_D07P1.txt';
    --*/ BULK INSERT input.day07 FROM '/var/aoc/input_D07P1.txt';

END;
GO

--SELECT * FROM input.day07;
GO

DROP TABLE IF EXISTS input.day07_constraints;
GO

IF OBJECT_ID('input.day07_constraints', 'U') IS NULL
BEGIN

    CREATE TABLE input.day07_constraints (
        Item VARCHAR(6) NOT NULL,
        Line VARCHAR(100) NOT NULL,
        CoordX INT NULL,
        CoordY INT NULL,
        Stmt VARCHAR(10) NOT NULL,
        SignX INT NULL,
        DeltaX INT NULL,
        SignY INT NULL,
        DeltaY INT NULL,
        ItemFrom VARCHAR(6) NULL,
        ItemTo VARCHAR(6) NULL

        --CONSTRAINT PK_input_day07_constraints PRIMARY KEY CLUSTERED (Item, Stmt)
    );

    CREATE UNIQUE NONCLUSTERED INDEX IX_input_day07_constraints_Item_Stmt_ItemFrom_ItemTo ON input.day07_constraints (Item, Stmt, ItemFrom, ItemTo);

END;
GO

WITH Splits
AS (
    SELECT
        I.Line,
        ROW_NUMBER() OVER (PARTITION BY I.Line ORDER BY (SELECT NULL)) AS rn,
        SS.value

    FROM input.day07 I
    CROSS APPLY STRING_SPLIT(I.Line, ' ') SS
)
INSERT INTO input.day07_constraints
(
    Item,
    Line,
    CoordX,
    CoordY,
    Stmt,
    SignX,
    DeltaX,
    SignY,
    DeltaY,
    ItemFrom,
    ItemTo
)
-- is at: specific coordinates
SELECT
    S1.value AS Item,
    S2.Line,
    CONVERT(INT, SUBSTRING(S4.value, 1, CHARINDEX(',', S4.value) - 1)) AS CoordX,
    CONVERT(INT, SUBSTRING(S4.value, CHARINDEX(',', S4.value) + 1, LEN(S4.value))) AS CoordY,
    'is at' AS Stmt,
    NULL,
    NULL,
    NULL,
    NULL,
    NULL,
    NULL

FROM Splits S2
INNER JOIN Splits S3 ON S3.Line = S2.Line AND S3.value = 'at'
INNER JOIN Splits S1 ON S1.Line = S2.Line AND S1.rn = 1
INNER JOIN Splits S4 ON S4.Line = S2.Line AND S4.rn = 4
WHERE S2.rn = 2;
GO

WITH Splits
AS (
    SELECT
        I.Line,
        ROW_NUMBER() OVER (PARTITION BY I.Line ORDER BY (SELECT NULL)) AS rn,
        SS.value

    FROM input.day07 I
    CROSS APPLY STRING_SPLIT(I.Line, ' ') SS
)
INSERT INTO input.day07_constraints
(
    Item,
    Line,
    CoordX,
    CoordY,
    Stmt,
    SignX,
    DeltaX,
    SignY,
    DeltaY,
    ItemFrom,
    ItemTo
)
-- relative: position with respect to another point
SELECT
    S1.value,
    S2.Line,
    NULL,
    NULL,
    'relative',
    CASE LEFT(S3.value, 1) WHEN '+' THEN 1 WHEN '-' THEN -1 ELSE NULL END,
    CONVERT(INT, SUBSTRING(S3.value, 2, CHARINDEX(',', S3.value) - 2)),
    CASE SUBSTRING(S3.Value, CHARINDEX(',', S3.value) + 1, 1) WHEN '+' THEN 1 WHEN '-' THEN -1 ELSE NULL END,
    CONVERT(INT, SUBSTRING(S3.value, CHARINDEX(',', S3.value) + 2, LEN(S3.value))),
    S5.value,
    NULL

FROM Splits S2
INNER JOIN Splits S3 ON S3.Line = S2.Line AND LEFT(S3.value, 1) IN ('+', '-')
INNER JOIN Splits S1 ON S1.Line = S2.Line AND S1.rn = 1
INNER JOIN Splits S5 ON S5.Line = S2.Line AND S5.rn = 5
WHERE S2.value = 'is';
GO

WITH Splits
AS (
    SELECT
        I.Line,
        ROW_NUMBER() OVER (PARTITION BY I.Line ORDER BY (SELECT NULL)) AS rn,
        SS.value

    FROM input.day07 I
    CROSS APPLY STRING_SPLIT(I.Line, ' ') SS
)
INSERT INTO input.day07_constraints
(
    Item,
    Line,
    CoordX,
    CoordY,
    Stmt,
    SignX,
    DeltaX,
    SignY,
    DeltaY,
    ItemFrom,
    ItemTo
)
-- between
SELECT
    S1.value,
    S2.Line,
    NULL,
    NULL,
    'between',
    NULL,
    NULL,
    NULL,
    NULL,
    S4.value,
    S6.value

FROM Splits S2
INNER JOIN Splits S3 ON S3.Line = S2.Line AND S3.value = 'between'
INNER JOIN Splits S1 ON S1.Line = S2.Line AND S1.rn = 1
INNER JOIN Splits S4 ON S4.Line = S2.Line AND S4.rn = 4
INNER JOIN Splits S6 ON S6.Line = S2.Line AND S6.rn = 6
WHERE S2.value = 'is';
GO

INSERT INTO input.day07_constraints
(
    Item,
    Line,
    CoordX,
    CoordY,
    Stmt,
    SignX,
    DeltaX,
    SignY,
    DeltaY,
    ItemFrom,
    ItemTo
)
SELECT
    C.ItemFrom,
    C.Line,
    C.CoordX,
    C.CoordY,
    C.Stmt,
    C.SignX * -1,
    C.DeltaX,
    C.SignY * -1,
    C.DeltaY,
    C.Item,
    C.ItemTo

FROM input.day07_constraints C
LEFT JOIN input.day07_constraints CC ON CC.Item = C.ItemFrom
WHERE C.Stmt = 'relative'
    AND CC.Item IS NULL;
GO

--SELECT * FROM input.day07_constraints;
GO

SET STATISTICS IO, TIME OFF; SET NOCOUNT ON;
GO

DECLARE @Inserts INT = 1;

WHILE @Inserts > 0
BEGIN

    WITH Updates
    AS (
        SELECT
            C.Item,
            F.CoordX + C.SignX * C.DeltaX AS CoordX_NEW,
            F.CoordY + C.SignY * C.DeltaY AS CoordY_NEW

        FROM input.day07_constraints C
        INNER JOIN input.day07_constraints F ON F.Item = C.ItemFrom
            AND F.CoordX IS NOT NULL
        WHERE C.CoordX IS NULL
            AND C.Stmt = 'relative'

        UNION ALL

        SELECT
            C.Item,
            (F.CoordX + T.CoordX ) / 2 AS CoordX_NEW,
            (F.CoordY + T.CoordY ) / 2 AS CoordY_NEW

        FROM input.day07_constraints C
        INNER JOIN input.day07_constraints F ON F.Item = C.ItemFrom
            AND F.CoordX IS NOT NULL
        INNER JOIN input.day07_constraints T ON T.Item = C.ItemTo
            AND T.CoordX IS NOT NULL
        WHERE C.CoordX IS NULL
            AND C.Stmt = 'between'
    )
    UPDATE C
    SET C.CoordX = U.CoordX_NEW,
        C.CoordY = U.CoordY_NEW

    FROM input.day07_constraints C
    INNER JOIN Updates U ON U.Item = C.Item
    WHERE C.CoordX IS NULL;

    SET @Inserts = @@ROWCOUNT;

    WITH Duplicates
    AS (
        SELECT REPLACE(Line, Item, 'Item') AS LineReplaced
        FROM input.day07_constraints
        GROUP BY REPLACE(Line, Item, 'Item')
        HAVING COUNT(1) > 1
    ),
    Updates
    AS (
        SELECT
            C1.Item,
            C.CoordX AS CoordX_NEW,
            C.CoordY AS CoordY_NEW

        FROM input.day07_constraints C
        INNER JOIN Duplicates D ON D.LineReplaced = REPLACE(C.Line, C.Item, 'Item')
        INNER JOIN input.day07_constraints C1 ON D.LineReplaced = REPLACE(C1.Line, C1.Item, 'Item')
            AND C1.CoordX IS NULL
        WHERE C.CoordX IS NOT NULL
    )
    UPDATE C
    SET C.CoordX = U.CoordX_NEW,
        C.CoordY = U.CoordY_NEW

    FROM input.day07_constraints C
    INNER JOIN Updates U ON U.Item = C.Item
    WHERE C.CoordX IS NULL;

    SELECT @Inserts = @Inserts + @@ROWCOUNT;

    INSERT INTO input.day07_constraints
    (
        Item,
        Line,
        CoordX,
        CoordY,
        Stmt
    )
    SELECT
        CASE WHEN F.CoordX IS NULL THEN C.ItemFrom ELSE C.ItemTo END AS Item,
        C.Line + '*' AS Line,
        C.CoordX - (COALESCE(F.CoordX, 0) + COALESCE(T.CoordX, 0) - C.CoordX) AS CoordX,
        C.CoordY - (COALESCE(F.CoordY, 0) + COALESCE(T.CoordY, 0) - C.CoordY) AS CoordY,
        'is at' AS Stmt

    FROM input.day07_constraints C
    LEFT JOIN input.day07_constraints F ON F.Item = C.ItemFrom
    LEFT JOIN input.day07_constraints T ON T.Item = C.ItemTo
    LEFT JOIN input.day07_constraints CC ON CC.Item = CASE WHEN F.CoordX IS NULL THEN C.ItemFrom ELSE C.ItemTo END
        AND CC.Stmt = 'is at'
    WHERE C.Stmt = 'between'
        AND C.CoordX IS NOT NULL
        AND (
            (F.CoordX IS NULL AND T.CoordX IS NOT NULL)
            OR (F.CoordX IS NOT NULL AND T.CoordX IS NULL)
        )
        AND CC.Item IS NULL;

    SELECT @Inserts = @Inserts + @@ROWCOUNT;

    --IF EXISTS (SELECT * FROM input.day07_constraints WHERE Item = 'SHOVEL' AND CoordX IS NOT NULL) BREAK;

    PRINT CONCAT('Inserts: ', @Inserts);

END;
GO

SET STATISTICS IO, TIME ON; SET NOCOUNT ON;
GO

SELECT
    CONCAT(C.CoordX, ',', C.CoordY) AS response1

FROM input.day07_constraints C
WHERE C.Item = 'SHOVEL';
GO

/* Points' visualization. Look ma, no X!

SELECT
    C.Item,
    C.CoordX,
    C.CoordY,
    geometry::Point(C.CoordX, C.CoordY, 0).STBuffer(20)

FROM input.day07_constraints C
WHERE C.CoordX IS NOT NULL
ORDER BY C.Item;
GO

*/

DROP TABLE IF EXISTS input.day07_X_constraints;
GO

SELECT
    C.Item,
    C.CoordX,
    C.CoordY,
    C.Stmt,
    C.SignX,
    C.DeltaX,
    C.SignY,
    C.DeltaY,
    C.ItemFrom,
    C.ItemTo,
    0 AS Depth

INTO input.day07_X_constraints

FROM input.day07_constraints C
WHERE 'X' IN (C.Item, C.ItemFrom, C.ItemTo);
GO

DECLARE @Inserts INT = 1,
    @Depth INT = 0;

WHILE @Inserts > 0
BEGIN

    INSERT INTO input.day07_X_constraints
    (
        Item,
        CoordX,
        CoordY,
        Stmt,
        SignX,
        DeltaX,
        SignY,
        DeltaY,
        ItemFrom,
        ItemTo,
        Depth
    )
    SELECT DISTINCT
        C.Item,
        C.CoordX,
        C.CoordY,
        C.Stmt,
        C.SignX,
        C.DeltaX,
        C.SignY,
        C.DeltaY,
        C.ItemFrom,
        C.ItemTo,
        XC.Depth + 1
    
    FROM input.day07_X_constraints XC
    INNER JOIN input.day07_constraints C ON C.Item IN (XC.ItemFrom, XC.ItemTo)
        OR C.ItemTo IN (XC.Item, XC.ItemFrom, XC.ItemTo)
        OR C.ItemFrom IN (XC.Item, XC.ItemFrom, XC.ItemTo)
    LEFT JOIN input.day07_X_constraints XCC ON XCC.Item = C.Item
    WHERE XC.Depth = @Depth
        AND XCC.Item IS NULL;

    SET @Inserts = @@ROWCOUNT;
    SET @Depth += 1;

END;
GO

SELECT
    *

FROM input.day07_X_constraints XC;
GO



/* Garbage queries


SELECT DISTINCT
    C.CoordX,
    C.CoordY,
    ABS(CA.CoordX - C.CoordX) + ABS(CA.CoordY - C.CoordY) AS CrossSize

FROM input.day07_constraints C
INNER JOIN input.day07_constraints CA ON CA.CoordX IS NOT NULL AND NOT (CA.CoordX = C.CoordX AND CA.CoordY = C.CoordY)
INNER JOIN input.day07_constraints CB ON CB.CoordX = C.CoordX - (CA.CoordX - C.CoordX) AND CB.CoordY = CA.CoordY
INNER JOIN input.day07_constraints CC ON CC.CoordX = CB.CoordX AND CC.CoordY = C.CoordY - (CB.CoordY - C.CoordY)
INNER JOIN input.day07_constraints CD ON CD.CoordX = CA.CoordX AND CD.CoordY = CC.CoordY
WHERE C.CoordX IS NOT NULL;
GO

DROP TABLE IF EXISTS C;
GO

SELECT
    *,
    0 AS Level

INTO C

FROM input.day07_constraints
WHERE 'X' IN (Item, ItemFrom, ItemTo);
GO

ALTER TABLE dbo.C ADD CONSTRAINT PK_C PRIMARY KEY CLUSTERED (Item);
GO

DECLARE @CoordsCount INT = 0,
    @Level INT = 0;

WHILE @CoordsCount = 0
BEGIN

    INSERT INTO dbo.C
    SELECT
        C.*,
        @Level + 1

    FROM dbo.C XT
    INNER JOIN input.day07_constraints C ON (
        XT.ItemFrom IN (C.Item, C.ItemFrom, C.ItemTo)
        OR XT.ItemTo IN (C.ItemTo, C.ItemFrom, C.ItemTo)
    )
    LEFT JOIN dbo.C CC ON CC.Item = C.Item
    WHERE CC.Item IS NULL;

    SELECT @CoordsCount = COUNT(1) FROM dbo.C WHERE CoordX IS NOT NULL;

    SET @Level += 1;

    IF @Level = 10 BREAK;

END;
GO

SELECT * FROM dbo.C;
GO

SELECT * FROM input.day07_constraints WHERE Item = 'BRPJC'



WITH XTree
AS (
    SELECT
        *,
        0 AS Level

    FROM input.day07_constraints
    WHERE 'X' IN (Item, ItemFrom, ItemTo)

    UNION ALL

    SELECT
        C.*,
        XT.Level + 1

    FROM XTree XT
    INNER JOIN input.day07_constraints C ON (
        XT.ItemFrom IN (C.Item, C.ItemFrom, C.ItemTo)
        OR XT.ItemTo IN (C.ItemTo, C.ItemFrom, C.ItemTo)
    )
    WHERE C.Item <> XT.Item
        AND XT.Level < 10
)
SELECT
    *
FROM XTree XT
WHERE XT.CoordX IS NOT NULL;
GO


UNION ALL SELECT * FROM input.day07_constraints WHERE 'RWCSRS' IN (Item, ItemFrom, ItemTo)
UNION ALL SELECT * FROM input.day07_constraints WHERE 'BRPJC' IN (Item, ItemFrom, ItemTo)
UNION ALL SELECT * FROM input.day07_constraints WHERE 'BCDBRH' IN (Item, ItemFrom, ItemTo)
UNION ALL SELECT * FROM input.day07_constraints WHERE 'MJSM' IN (Item, ItemFrom, ItemTo)
UNION ALL SELECT * FROM input.day07_constraints WHERE 'WKKRPM' IN (Item, ItemFrom, ItemTo)
UNION ALL SELECT * FROM input.day07_constraints WHERE 'WKKRPM' IN (Item, ItemFrom, ItemTo)

SELECT
    MIN(C.CoordX),
    MAX(C.CoordX),
    MIN(C.CoordY),
    MAX(C.CoordY),
    0.5 * (MIN(C.CoordX) + MAX(C.CoordX)),
    0.5 * (MIN(C.CoordY) + MAX(C.CoordY))

FROM input.day07_constraints C
WHERE C.CoordX IS NOT NULL

*/
