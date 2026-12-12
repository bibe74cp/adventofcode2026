USE AdventOfCode2026;
GO

SET STATISTICS IO, TIME OFF; SET NOCOUNT OFF;
GO

/* --- Day 12: Unfathomable Workshop --- (https://adventofcode.com/2026/day/12): BEGIN */

DROP TABLE IF EXISTS input.day12;
GO

IF OBJECT_ID('input.day12', 'U') IS NULL
BEGIN

    CREATE TABLE input.day12 (
        Line VARCHAR(100) COLLATE SQL_Latin1_General_CP1_CS_AS NOT NULL
    );

    --/*
    BULK INSERT input.day12 FROM '/var/aoc/sample_D12P1.txt';
    --*/ BULK INSERT input.day12 FROM '/var/aoc/input_D12P1.txt';

    ALTER TABLE input.day12 ADD LineIndex INT NOT NULL IDENTITY (1, 1);

END;
GO

--SELECT * FROM input.day12;
GO

DROP TABLE IF EXISTS input.day12_definitions;
GO

IF OBJECT_ID('input.day12_definitions', 'U') IS NULL
BEGIN

    DECLARE @RoomSize INT;

    WITH EmptyLines
    AS (
        SELECT
            I.LineIndex,
            ROW_NUMBER() OVER (ORDER BY I.LineIndex) AS rn

        FROM input.day12 I
        WHERE I.Line = ''
    )
    SELECT
        @RoomSize = EL2.LineIndex - EL1.LineIndex - 1

    FROM EmptyLines EL1
    INNER JOIN EmptyLines EL2 ON EL2.rn = EL1.rn + 1
    WHERE EL1.rn = 1;

    WITH Rooms
    AS (
        SELECT
            I.Line,
            I.LineIndex
        
        FROM input.day12 I
        WHERE I.Line LIKE 'Room "_":'
    )
    SELECT
        SUBSTRING(R.Line, CHARINDEX('"', R.Line) + 1, 1) AS Room,
        ROW_NUMBER() OVER (PARTITION BY R.Line ORDER BY RN.value) AS LineIndex,
        LR.Line AS RecursiveLine,
        LM.Line AS MundaneLine

    INTO input.day12_definitions

    FROM Rooms R
    CROSS APPLY GENERATE_SERIES(1, @RoomSize) RN
    INNER JOIN input.day12 LR ON LR.LineIndex = R.LineIndex + 1 + RN.value
    INNER JOIN input.day12 LM ON LM.LineIndex = R.LineIndex + 2 + @RoomSize + RN.value;

    
    ALTER TABLE input.day12_definitions ALTER COLUMN Room CHAR(1) COLLATE SQL_Latin1_General_CP1_CS_AS NOT NULL;
    ALTER TABLE input.day12_definitions ALTER COLUMN LineIndex BIGINT NOT NULL;

    ALTER TABLE input.day12_definitions ALTER COLUMN RecursiveLine VARCHAR(100) COLLATE SQL_Latin1_General_CP1_CS_AS NOT NULL;

    ALTER TABLE input.day12_definitions ADD CONSTRAINT PK_input_day12_definitions PRIMARY KEY CLUSTERED (Room, LineIndex);

END;
GO

SELECT * FROM input.day12_definitions;
GO

/* Day 12: END */

