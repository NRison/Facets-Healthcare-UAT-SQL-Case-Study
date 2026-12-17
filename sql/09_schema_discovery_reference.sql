/* SCRIPT 09 - SCHEMA DISCOVERY AND SAFE RETEST REFERENCE */
-- After reopening SSMS, verify database context first.
SELECT DB_NAME() AS CurrentDatabase;
GO
USE Facets_UAT_Lab;
GO
SELECT DB_NAME() AS CurrentDatabase;
GO

-- Confirm a table and its actual columns before writing a query.
SELECT TABLE_SCHEMA, TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_NAME IN ('Enrollment','ClaimHeader','ClaimLine')
ORDER BY TABLE_NAME;
GO

SELECT COLUMN_NAME, DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'Enrollment'
ORDER BY ORDINAL_POSITION;
GO
SELECT COLUMN_NAME, DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'ClaimHeader'
ORDER BY ORDINAL_POSITION;
GO
SELECT COLUMN_NAME, DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'ClaimLine'
ORDER BY ORDINAL_POSITION;
GO

-- The real column is TermDate. Alias it only for report readability:
SELECT TermDate AS TerminationDate
FROM dbo.Enrollment;
GO

-- Schema discovery is read-only; use it before drafting validation queries.
