USE [master]
GO

IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = N'AdventOfCode2026') CREATE DATABASE [AdventOfCode2026];
GO

USE AdventOfCode2026;
GO

IF SCHEMA_ID('input') IS NULL EXEC('CREATE SCHEMA input AUTHORIZATION dbo;');
GO
