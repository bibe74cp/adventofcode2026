USE AdventOfCode2026;
GO

SET STATISTICS IO, TIME OFF; SET NOCOUNT OFF;
GO

/* --- Day 5: Rhythmic Factory --- (https://adventofcode.com/2026/day/5): BEGIN */

DROP TABLE IF EXISTS input.day05;
GO

IF OBJECT_ID('input.day05', 'U') IS NULL
BEGIN

	CREATE TABLE input.day05 (
		Line VARCHAR(100) NOT NULL
	);

	/*
	BULK INSERT input.day05 FROM '/var/aoc/sample_D05P1.txt';
	--*/ BULK INSERT input.day05 FROM '/var/aoc/input_D05P1.txt';
	
	--ALTER TABLE input.day05 ADD LineIndex INT NOT NULL IDENTITY(1, 1) CONSTRAINT PK_input_day05 PRIMARY KEY CLUSTERED;

END;
GO

CREATE OR ALTER FUNCTION input.ufn_DecToOct (
	@Number INT
)
RETURNS INT
AS
BEGIN
	IF @Number = 0 RETURN 0;

	DECLARE @Num VARCHAR(10) = '';
	DECLARE @N INT = @Number;

	WHILE @N > 0
	BEGIN
		SET @Num = CAST(@N % 8 AS CHAR(1)) + @Num;
		SET @N = @N / 8;
	END;

	RETURN CONVERT(INT, @Num);
END;
GO

--SELECT input.ufn_DecToOct(123), input.ufn_DecToOct(input.ufn_DecToOct(123));
GO

CREATE OR ALTER FUNCTION input.ufn_RunCommand (
	@Number INT,
	@Move VARCHAR(10)
)
RETURNS INT
AS
BEGIN

	DECLARE @ret INT;

	IF @Move LIKE '_bksp_' SELECT @ret = @Number / 10;
	IF @Move LIKE '_oct_' SELECT @ret = input.ufn_DecToOct(@Number);
	IF @Move LIKE '__->__' SELECT @ret = CONVERT(INT, REPLACE(CONVERT(VARCHAR(10), @Number), SUBSTRING(@Move, 2, 1), SUBSTRING(@Move, 5, 1)));
	IF @Move LIKE '_/__' SELECT @ret = @Number / CONVERT(INT, SUBSTRING(@Move, 3, 1));
	IF @Move LIKE '_*__' SELECT @ret = @Number * CONVERT(INT, SUBSTRING(@Move, 3, 1));
	IF @Move LIKE '___' SELECT @ret = @Number * 10 + CONVERT(INT, SUBSTRING(@Move, 2, 1));

	IF @ret > 9999 RETURN @Number;

	RETURN @ret;
END;
GO

--SELECT input.ufn_RunCommand(0, '[9]');
--SELECT input.ufn_RunCommand(0, '[*3]');
--SELECT input.ufn_RunCommand(9, '[*3]');
--SELECT input.ufn_RunCommand(0, '[/4]');
--SELECT input.ufn_RunCommand(9, '[/4]');
--SELECT input.ufn_RunCommand(12, '[/4]');
--SELECT input.ufn_RunCommand(101, '[1->4]');
--SELECT input.ufn_RunCommand(3, '[oct]');
--SELECT input.ufn_RunCommand(8, '[oct]');
--SELECT input.ufn_RunCommand(9, '[oct]');
--SELECT input.ufn_RunCommand(120, '[bksp]');
--SELECT input.ufn_RunCommand(12, '[bksp]');
--SELECT input.ufn_RunCommand(1, '[bksp]');
GO

DROP TABLE IF EXISTS input.day05_outcomes;
GO

CREATE TABLE input.day05_outcomes (
	Number INT NOT NULL CONSTRAINT PK_day05_outcomes PRIMARY KEY CLUSTERED,
	IsProcessed BIT NOT NULL CONSTRAINT DFT_day05_IsProcessed DEFAULT (0)
);
GO

INSERT INTO input.day05_outcomes (Number) VALUES (0);
GO

CREATE OR ALTER PROCEDURE input.day05_move (
	@Inserts INT OUTPUT
)
AS
BEGIN

	SET NOCOUNT ON;

	DROP TABLE IF EXISTS #outcomes;

	WITH Moves
	AS (
		SELECT
			SS.value AS Move
		FROM input.day05 I
		CROSS APPLY STRING_SPLIT(I.Line, ' ') SS
	),
	Outcomes
	AS (
		SELECT input.ufn_RunCommand(O.Number, M.Move) AS Outcome
		FROM input.day05_outcomes O
		CROSS JOIN Moves M
		WHERE O.IsProcessed = CAST(0 AS BIT)
	)
	SELECT DISTINCT
		O.Outcome

	INTO #outcomes

	FROM Outcomes O
	WHERE O.Outcome IS NOT NULL
		AND NOT EXISTS (SELECT * FROM input.day05_outcomes OO WHERE OO.Number = O.Outcome);

	SET @Inserts = @@ROWCOUNT;

	UPDATE input.day05_outcomes SET IsProcessed = CAST(1 AS BIT) WHERE IsProcessed = CAST(0 AS BIT);

	INSERT INTO input.day05_outcomes (Number)
	SELECT Outcome FROM #outcomes;

END;
GO

SET STATISTICS IO, TIME ON; SET NOCOUNT ON;
GO

DECLARE @Inserts INT = 1;

EXEC input.day05_move @Inserts = @Inserts OUTPUT;
GO 3

SELECT SUM(Number) AS response1 FROM input.day05_outcomes;
GO

DECLARE @Inserts INT = 1;

WHILE @Inserts > 0
BEGIN

	EXEC input.day05_move @Inserts = @Inserts OUTPUT;

END;
GO

SELECT SUM(Number) AS response2 FROM input.day05_outcomes;
GO
