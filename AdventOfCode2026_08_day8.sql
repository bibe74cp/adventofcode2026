USE AdventOfCode2026;
GO

SET STATISTICS IO, TIME OFF; SET NOCOUNT OFF;
GO

/* --- Day 8: Word Pass --- (https://adventofcode.com/2026/day/8): BEGIN */

DROP TABLE IF EXISTS input.day08;
GO

IF OBJECT_ID('input.day08', 'U') IS NULL
BEGIN

    CREATE TABLE input.day08 (
        Line VARCHAR(100) NOT NULL
    );

    /*
    BULK INSERT input.day08 FROM '/var/aoc/sample_D08P1.txt';
    --*/ BULK INSERT input.day08 FROM '/var/aoc/input_D08P1.txt';

END;
GO

DROP TABLE IF EXISTS input.day08_parameters;
GO

DECLARE @Seed VARCHAR(10),
    @PasswordStart BIGINT,
    @PasswordLength BIGINT;

WITH ParamNames
AS (
    SELECT
        'Seed' AS ParamName

    UNION ALL SELECT 'Password start'
    UNION ALL SELECT 'Password length'
)
SELECT
    @Seed = MAX(CASE WHEN PN.ParamName = 'Seed' THEN SUBSTRING(I.Line, LEN(PN.ParamName) + 3, LEN(I.Line)) ELSE NULL END),
    @PasswordStart = MAX(CASE WHEN PN.ParamName = 'Password start' THEN SUBSTRING(I.Line, LEN(PN.ParamName) + 3, LEN(I.Line)) ELSE NULL END),
    @PasswordLength = MAX(CASE WHEN PN.ParamName = 'Password length' THEN SUBSTRING(I.Line, LEN(PN.ParamName) + 3, LEN(I.Line)) ELSE NULL END)
    
FROM ParamNames PN
INNER JOIN input.day08 I ON I.Line LIKE PN.ParamName + ': %';

--SELECT @Seed, @PasswordStart, @PasswordLength;

WITH PasswordTree
AS (
    SELECT
        CONVERT(VARCHAR(MAX), @Seed) AS Letters,
        1 AS Step,
        CONVERT(VARCHAR(MAX), SUBSTRING(@Seed, 1, 1)) AS Suffix

    UNION ALL

    SELECT
        PT.Letters + REVERSE(PT.Suffix),
        PT.Step + 1,
        SUBSTRING(PT.Letters, PT.Step + 1, PT.Step + 1)

    FROM PasswordTree PT
    WHERE LEN(PT.Letters) <= @PasswordStart + @PasswordLength
)
SELECT
    SUBSTRING(MAX(PT.Letters), @PasswordStart, @PasswordLength) AS response1

FROM PasswordTree PT;

/*

WITH PasswordTree
AS (
    SELECT
        CONVERT(VARCHAR(MAX), @Seed) AS Letters,
        1 AS Step,
        REVERSE(CONVERT(VARCHAR(MAX), SUBSTRING(@Seed, 1, 1))) AS NextSuffix,
        CONVERT(INT, LEN(@Seed)) AS LettersLength,
        5 AS LettersLength2

    UNION ALL

    SELECT
        PT.Letters + PT.NextSuffix,
        PT.Step + 1,
        SUBSTRING(PT.Letters, PT.Step + 1, PT.Step + 1),
        CONVERT(INT, LEN(PT.Letters + PT.NextSuffix)),
        5 + (PT.Step * (PT.Step + 1) / 2)

    FROM PasswordTree PT
    WHERE LEN(PT.Letters) <= 100000 --@PasswordStart + @PasswordLength
)
SELECT
    *

FROM PasswordTree PT
OPTION (MAXRECURSION 1000);
GO

DECLARE @Seed VARCHAR(10),
    @PasswordStart BIGINT,
    @PasswordLength BIGINT;

WITH ParamNames
AS (
    SELECT
        'Seed' AS ParamName

    UNION ALL SELECT 'Password start'
    UNION ALL SELECT 'Password length'
)
SELECT
    @Seed = MAX(CASE WHEN PN.ParamName = 'Seed' THEN SUBSTRING(I.Line, LEN(PN.ParamName) + 3, LEN(I.Line)) ELSE NULL END),
    @PasswordStart = MAX(CASE WHEN PN.ParamName = 'Password start' THEN SUBSTRING(I.Line, LEN(PN.ParamName) + 3, LEN(I.Line)) ELSE NULL END),
    @PasswordLength = MAX(CASE WHEN PN.ParamName = 'Password length' THEN SUBSTRING(I.Line, LEN(PN.ParamName) + 3, LEN(I.Line)) ELSE NULL END)
    
FROM ParamNames PN
INNER JOIN input.day08 I ON I.Line LIKE PN.ParamName + ': %';

WITH PasswordTree
AS (
    SELECT
        CONVERT(VARCHAR(MAX), @Seed) AS Letters,
        1 AS Step,
        CONVERT(VARCHAR(MAX), SUBSTRING(@Seed, 1, 1)) AS Suffix,
        CONVERT(BIGINT, @PasswordStart + 100000000000000) AS RealPasswordStart

    UNION ALL

    SELECT
        SUBSTRING(PT.Letters + REVERSE(PT.Suffix), PT.Step, LEN(PT.Letters + PT.Suffix)),
        PT.Step + 1,
        SUBSTRING(PT.Letters, 1, PT.Step + 1),
        CONVERT(BIGINT, PT.RealPasswordStart - PT.Step)

    FROM PasswordTree PT
    WHERE LEN(PT.Letters) <= 10000 -- PT.RealPasswordStart + @PasswordLength
)
SELECT
    *

FROM PasswordTree PT
ORDER BY PT.Step DESC
OPTION (MAXRECURSION 32767);

*/
