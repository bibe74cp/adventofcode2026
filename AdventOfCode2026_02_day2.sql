USE AdventOfCode2026;
GO

SET STATISTICS IO, TIME OFF; SET NOCOUNT OFF;
GO

/* --- Day 2: Fulminating Farmland --- (https://adventofcode.com/2026/day/2): BEGIN */

DROP TABLE IF EXISTS input.day02;
GO

IF OBJECT_ID('input.day02', 'U') IS NULL
BEGIN

	CREATE TABLE input.day02 (
		Program VARCHAR(MAX) NOT NULL
	);

	/*
	BULK INSERT input.day02 FROM '/var/aoc/sample_D02P1.txt';
	--*/ BULK INSERT input.day02 FROM '/var/aoc/input_D02P1.txt';
	
END;
GO

DROP TABLE IF EXISTS input.day02_steps;
GO

IF OBJECT_ID('input.day02_steps', 'U') IS NULL
BEGIN

	DECLARE @Pattern VARCHAR(6) = 'roygbv';

	WITH Steps
	AS (
		SELECT
			SUBSTRING(@Pattern, A.value, 1) AS StartColor,
			SUBSTRING(@Pattern, B.value, 1) AS StopColor,
			A.value AS StartValue,
			B.value AS StopValue

		FROM GENERATE_SERIES(1, LEN(@Pattern)) A
		CROSS JOIN GENERATE_SERIES(1, LEN(@Pattern)) B
	)
	SELECT
		S.StartColor,
        S.StopColor,
        S.StartValue,
        S.StopValue,
		--SUBSTRING(@Pattern + @Pattern, S.StartValue, LEN(@Pattern + @Pattern)),
		CASE WHEN S.StartColor = S.StopColor THEN LEN(@Pattern) ELSE CHARINDEX(S.StopColor, SUBSTRING(@Pattern + @Pattern, S.StartValue, LEN(@Pattern + @Pattern))) - 1 END AS Distance

	INTO input.day02_steps

	FROM Steps S
	ORDER BY S.StartValue,
		S.StopValue;

END;
GO

CREATE OR ALTER FUNCTION input.ufn_day02_calculate_distance (
	@Program VARCHAR(MAX),
	@StartColor CHAR(1) = 'r'
)
RETURNS INT
AS
BEGIN
	DECLARE @Prg VARCHAR(MAX) = @StartColor + @Program,
		@ret INT = 0;

	WHILE (LEN(@Prg) > 0)
	BEGIN
		SELECT TOP (1) @ret = @ret + S.Distance FROM input.day02_steps S WHERE S.StartColor = SUBSTRING(@Prg, 1, 1) AND S.StopColor = SUBSTRING(@Prg, 2, 1);
		SELECT @Prg = SUBSTRING(@Prg, 2, LEN(@Prg));
	END;
	
	RETURN @ret;
END;
GO

CREATE OR ALTER FUNCTION input.ufn_day02_rearrange_program (
	@Program VARCHAR(MAX)
)
RETURNS VARCHAR(MAX)
AS
BEGIN

	--DECLARE @Program VARCHAR(MAX) = 'vrvbvg';
	DECLARE @Pattern VARCHAR(6) = 'roygbv',
		@ret VARCHAR(MAX) = '';

	SELECT
		--SUBSTRING(@Pattern, GS.value, 1) AS Color,
		--S.Distance,
		--LEN(@Program) - LEN(REPLACE(@Program, SUBSTRING(@Pattern, GS.value, 1), '')) AS ColorOccurrences,
		@ret = @ret + REPLICATE(SUBSTRING(@Pattern, GS.value, 1), LEN(@Program) - LEN(REPLACE(@Program, SUBSTRING(@Pattern, GS.value, 1), '')))

	FROM GENERATE_SERIES(1, LEN(@Pattern)) GS
	INNER JOIN input.day02_steps S ON S.StartValue = 1 AND S.StopValue = GS.value
	WHERE LEN(@Program) - LEN(REPLACE(@Program, SUBSTRING(@Pattern, GS.value, 1), '')) > 0
	ORDER BY S.Distance DESC;

	RETURN @ret;
END;
GO

SET STATISTICS IO, TIME ON; SET NOCOUNT ON;
GO

SELECT
	I.Program,
	input.ufn_day02_calculate_distance(I.Program, 'r') AS response1,
	input.ufn_day02_rearrange_program(I.Program) AS ProgramRearranged,
	input.ufn_day02_calculate_distance(input.ufn_day02_rearrange_program(I.Program), 'r') AS response2

FROM input.day02 I;
GO
