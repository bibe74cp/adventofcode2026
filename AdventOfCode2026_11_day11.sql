USE AdventOfCode2026;
GO

SET STATISTICS IO, TIME OFF; SET NOCOUNT OFF;
GO

/* --- Day 11: Sprawling Warehouse --- (https://adventofcode.com/2026/day/11): BEGIN */

DROP TABLE IF EXISTS input.day11;
GO

IF OBJECT_ID('input.day11', 'U') IS NULL
BEGIN

    CREATE TABLE input.day11 (
        Line VARCHAR(150) NOT NULL
    );

    --/*
    BULK INSERT input.day11 FROM '/var/aoc/sample_D11P1.txt';
    --*/ BULK INSERT input.day11 FROM '/var/aoc/input_D11P1.txt';

    ALTER TABLE input.day11 ADD LineIndex INT NOT NULL IDENTITY (1, 1);

END;
GO

SELECT * FROM input.day11;
GO

DROP TABLE IF EXISTS input.day11_tokens;
GO

IF OBJECT_ID('input.day11_tokens', 'U') IS NULL
BEGIN

    SELECT
        I.LineIndex,
        I.Line,
        ROW_NUMBER() OVER (PARTITION BY I.LineIndex ORDER BY (SELECT NULL)) AS TokenIndex,
        SS.value AS Token

    INTO input.day11_tokens

    FROM input.day11 I
    CROSS APPLY STRING_SPLIT(I.Line, ' ') SS;

    ALTER TABLE input.day11_tokens ALTER COLUMN TokenIndex BIGINT NOT NULL;

    ALTER TABLE input.day11_tokens ADD CONSTRAINT PK_input_day11_tokens PRIMARY KEY CLUSTERED (LineIndex, TokenIndex);

END;
GO

CREATE OR ALTER FUNCTION input.ufn_day11_calculate (
    @AccValue BIGINT,
    @LineIndex BIGINT
)
RETURNS BIGINT
AS
BEGIN
    
    DECLARE @ret BIGINT;
    
    SELECT @ret = CASE
            WHEN COALESCE(T6.Token, '') = 'if' THEN CASE
                WHEN T8.Token = '>' AND @AccValue > CONVERT(BIGINT, T9.Token) THEN CASE
                    WHEN T3.Token = 'acc' AND T4.Token = '+' THEN @AccValue + CONVERT(BIGINT, T5.Token)
                    WHEN T3.Token = 'acc' AND T4.Token = '-' THEN @AccValue - CONVERT(BIGINT, T5.Token)
                    WHEN T5.Token = 'acc' AND T4.Token = '+' THEN CONVERT(BIGINT, T3.Token) + @AccValue
                    WHEN T5.Token = 'acc' AND T4.Token = '-' THEN CONVERT(BIGINT, T3.Token) - @AccValue
                    ELSE @AccValue
                END
                WHEN T8.Token = '<' AND @AccValue < CONVERT(BIGINT, T9.Token) THEN CASE
                    WHEN T3.Token = 'acc' AND T4.Token = '+' THEN @AccValue + CONVERT(BIGINT, T5.Token)
                    WHEN T3.Token = 'acc' AND T4.Token = '-' THEN @AccValue - CONVERT(BIGINT, T5.Token)
                    WHEN T5.Token = 'acc' AND T4.Token = '+' THEN CONVERT(BIGINT, T3.Token) + @AccValue
                    WHEN T5.Token = 'acc' AND T4.Token = '-' THEN CONVERT(BIGINT, T3.Token) - @AccValue
                    ELSE @AccValue
                END
                ELSE @AccValue
            END
            WHEN T3.Token = 'acc' AND T4.Token = '+' THEN @AccValue + CONVERT(BIGINT, T5.Token)
            WHEN T3.Token = 'acc' AND T4.Token = '-' THEN @AccValue - CONVERT(BIGINT, T5.Token)
            WHEN T5.Token = 'acc' AND T4.Token = '+' THEN CONVERT(BIGINT, T3.Token) - @AccValue
            WHEN T5.Token = 'acc' AND T4.Token = '-' THEN CONVERT(BIGINT, T3.Token) - @AccValue
            ELSE @AccValue
        END

    FROM input.day11 I
    INNER JOIN input.day11_tokens T1 ON T1.LineIndex = I.LineIndex AND T1.TokenIndex = 1
    INNER JOIN input.day11_tokens T2 ON T2.LineIndex = I.LineIndex AND T2.TokenIndex = 2
    INNER JOIN input.day11_tokens T3 ON T3.LineIndex = I.LineIndex AND T3.TokenIndex = 3
    LEFT JOIN input.day11_tokens T4 ON T4.LineIndex = I.LineIndex AND T4.TokenIndex = 4
    LEFT JOIN input.day11_tokens T5 ON T5.LineIndex = I.LineIndex AND T5.TokenIndex = 5
    LEFT JOIN input.day11_tokens T6 ON T6.LineIndex = I.LineIndex AND T6.TokenIndex = 6
    LEFT JOIN input.day11_tokens T7 ON T7.LineIndex = I.LineIndex AND T7.TokenIndex = 7
    LEFT JOIN input.day11_tokens T8 ON T8.LineIndex = I.LineIndex AND T8.TokenIndex = 8
    LEFT JOIN input.day11_tokens T9 ON T9.LineIndex = I.LineIndex AND T9.TokenIndex = 9
    WHERE I.LineIndex = @LineIndex;

    RETURN @ret;

END;
GO

--SELECT input.ufn_day11_calculate(2026, 1);
GO

DECLARE @AccValue BIGINT = 2026,
    @LineIndex BIGINT = 1,
    @Message VARCHAR(255);

WHILE @LineIndex <= (SELECT COUNT(1) FROM input.day11)
BEGIN

    SELECT @Message = REPLACE(REPLACE('Step %S%: %B% -> %A%', '%S%', @LineIndex), '%B%', @AccValue);

    SELECT @AccValue = input.ufn_day11_calculate(@AccValue, @LineIndex);

    SELECT @Message = REPLACE(@Message, '%A%', @AccValue);

    PRINT @Message;

    SET @LineIndex = @LineIndex + 1;

END;

SELECT @AccValue AS response1;
GO

DROP TABLE IF EXISTS input.day11_results;
GO

IF OBJECT_ID('input.day11_results', 'U') IS NULL
BEGIN

    SELECT
        1 AS LineIndex,
        CONVERT(BIGINT, 2026) AS Result

    INTO input.day11_results;

    ALTER TABLE input.day11_results ALTER COLUMN LineIndex BIGINT NOT NULL;
    ALTER TABLE input.day11_results ALTER COLUMN Result BIGINT NOT NULL;

    ALTER TABLE input.day11_results ADD CONSTRAINT PK_input_day11_results PRIMARY KEY CLUSTERED (LineIndex, Result);

END;
GO

CREATE OR ALTER FUNCTION input.ufn_day11_reverse (
    @AccValue BIGINT,
    @LineIndex BIGINT
)
RETURNS @retTable TABLE (
    Result BIGINT
)
AS
BEGIN
    
    DECLARE @ret BIGINT;

    SELECT * FROM input.day11;

    DECLARE @AccValue BIGINT = 2026,
        @LineIndex BIGINT = 12;

    SET @AccValue = 2385;
    SET @LineIndex = 11;

    WITH Candidates
    AS (
        SELECT CASE
                WHEN T3.Token = 'acc' AND T4.Token = '+' THEN @AccValue + CONVERT(BIGINT, T5.Token)
                WHEN T3.Token = 'acc' AND T4.Token = '-' THEN @AccValue - CONVERT(BIGINT, T5.Token)
                WHEN T5.Token = 'acc' AND T4.Token = '+' THEN CONVERT(BIGINT, T3.Token) - @AccValue
                WHEN T5.Token = 'acc' AND T4.Token = '-' THEN @AccValue - CONVERT(BIGINT, T3.Token)
                ELSE @AccValue
            END AS Candidate,
            CASE WHEN COALESCE(T6.Token, '') = 'if' THEN 1 ELSE 0 END AS ApplyBoundaries,
            CASE WHEN COALESCE(T6.Token, '') = 'if' AND T8.Token = '<' THEN CONVERT(BIGINT, T9.Token) ELSE NULL END AS MinBoundary,
            CASE WHEN COALESCE(T6.Token, '') = 'if' AND T8.Token = '>' THEN CONVERT(BIGINT, T9.Token) ELSE NULL END AS MaxBoundary

        FROM input.day11 I
        INNER JOIN input.day11_tokens T1 ON T1.LineIndex = I.LineIndex AND T1.TokenIndex = 1
        INNER JOIN input.day11_tokens T2 ON T2.LineIndex = I.LineIndex AND T2.TokenIndex = 2
        INNER JOIN input.day11_tokens T3 ON T3.LineIndex = I.LineIndex AND T3.TokenIndex = 3
        LEFT JOIN input.day11_tokens T4 ON T4.LineIndex = I.LineIndex AND T4.TokenIndex = 4
        LEFT JOIN input.day11_tokens T5 ON T5.LineIndex = I.LineIndex AND T5.TokenIndex = 5
        LEFT JOIN input.day11_tokens T6 ON T6.LineIndex = I.LineIndex AND T6.TokenIndex = 6
        LEFT JOIN input.day11_tokens T7 ON T7.LineIndex = I.LineIndex AND T7.TokenIndex = 7
        LEFT JOIN input.day11_tokens T8 ON T8.LineIndex = I.LineIndex AND T8.TokenIndex = 8
        LEFT JOIN input.day11_tokens T9 ON T9.LineIndex = I.LineIndex AND T9.TokenIndex = 9
        WHERE I.LineIndex = @LineIndex
    )
    SELECT
        C.Candidate

    FROM Candidates C

    INSERT INTO @retTable (
        Result
    )
    SELECT
        C.Candidate

    FROM Candidates C
    WHERE C.ApplyBoundaries = 0

    UNION

    SELECT 
        C.Candidate

    FROM Candidates C
    WHERE C.ApplyBoundaries = 1
        AND C.Candidate < C.MinBoundary
 
    UNION

    SELECT 
        C.Candidate

    FROM Candidates C
    WHERE C.ApplyBoundaries = 1
        AND C.Candidate > C.MaxBoundary;

    RETURN;

END;
GO

DECLARE @AccValue BIGINT = 2026,
    @LineIndex BIGINT;

SELECT @LineIndex = MAX(LineIndex) FROM input.day11;

WHILE @LineIndex > 0
BEGIN

    INSERT INTO input.day11_results
    (
        LineIndex,
        Result
    )
    SELECT
        @LineIndex - 1,
        REV.Result
    
    FROM input.day11_results R
    CROSS APPLY input.ufn_day11_reverse(R.Result, @LineIndex) REV
    WHERE R.LineIndex = 13 - @LineIndex

    SET @LineIndex = @LineIndex - 1;

END;
GO

SELECT * FROM input.day11_results
/* Day 11: END */
