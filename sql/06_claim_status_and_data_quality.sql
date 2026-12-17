/* SCRIPT 06 - CLAIM STATUS AND CLAIM-LINE DATA QUALITY
   Database: Facets_UAT_Lab | All records are synthetic.
   Note: Run after 01_create_database_schema_and_seed.sql.
*/
USE Facets_UAT_Lab;
GO

-- TEST 24: Inspect allowed claim statuses in the current dataset.
SELECT DISTINCT ClaimStatus
FROM dbo.ClaimHeader
ORDER BY ClaimStatus;
GO

-- TEST 25: Count claims by status.
SELECT ClaimStatus, COUNT(*) AS TotalClaims
FROM dbo.ClaimHeader
GROUP BY ClaimStatus
ORDER BY TotalClaims DESC;
GO

-- TEST 26: Flag NULL, blank, or unapproved statuses.
-- Lab-approved values for this exercise: Paid, Pending, Denied.
SELECT ClaimID, ClaimStatus,
    CASE
        WHEN ClaimStatus IS NULL THEN 'FAIL - Missing Status'
        WHEN LTRIM(RTRIM(ClaimStatus)) = '' THEN 'FAIL - Blank Status'
        WHEN ClaimStatus NOT IN ('Paid','Pending','Denied') THEN 'FAIL - Invalid Status'
        ELSE 'PASS - Valid Status'
    END AS ValidationResult
FROM dbo.ClaimHeader
ORDER BY ClaimID;
GO

-- TEST 27 / RETEST: the seed row CLM7001 begins as Received.
-- This lab exercise treats Received as outside the accepted final status list.
-- The update is a controlled synthetic-data correction, not a production instruction.
UPDATE dbo.ClaimHeader
SET ClaimStatus = 'Pending'
WHERE ClaimID = 'CLM7001';
GO

SELECT ClaimID, ClaimStatus
FROM dbo.ClaimHeader
WHERE ClaimID = 'CLM7001';
GO

-- TEST 28: Detect duplicate claim-line sequence numbers.
SELECT ClaimID, LineNumber, COUNT(*) AS DuplicateCount
FROM dbo.ClaimLine
GROUP BY ClaimID, LineNumber
HAVING COUNT(*) > 1;
GO

-- TEST 29: Detect non-positive line amounts.
SELECT ClaimID, LineNumber, ProcedureCode, Units, LineAmount
FROM dbo.ClaimLine
WHERE LineAmount <= 0;
GO

-- TEST 30: Detect non-positive units.
SELECT ClaimID, LineNumber, ProcedureCode, Units, LineAmount
FROM dbo.ClaimLine
WHERE Units <= 0;
GO

-- TEST 31: Detect missing/blank procedure codes.
SELECT ClaimID, LineNumber, ProcedureCode, Units, LineAmount
FROM dbo.ClaimLine
WHERE ProcedureCode IS NULL OR LTRIM(RTRIM(ProcedureCode)) = '';
GO

-- TEST 32: Detect claims without a matching member.
SELECT c.ClaimID, c.MemberID
FROM dbo.ClaimHeader AS c
LEFT JOIN dbo.Member AS m ON c.MemberID = m.MemberID
WHERE m.MemberID IS NULL;
GO

-- TEST 33: Detect claims without a matching provider.
SELECT c.ClaimID, c.ProviderID
FROM dbo.ClaimHeader AS c
LEFT JOIN dbo.Provider AS p ON c.ProviderID = p.ProviderID
WHERE p.ProviderID IS NULL;
GO

-- TEST 34: Reconcile each claim header amount with the sum of its lines.
SELECT h.ClaimID,
       h.ClaimAmount AS HeaderAmount,
       SUM(l.LineAmount) AS CalculatedLineTotal,
       CASE WHEN h.ClaimAmount = SUM(l.LineAmount)
            THEN 'PASS - Amounts Match'
            ELSE 'FAIL - Amount Mismatch'
       END AS ReconciliationResult
FROM dbo.ClaimHeader AS h
INNER JOIN dbo.ClaimLine AS l ON h.ClaimID = l.ClaimID
GROUP BY h.ClaimID, h.ClaimAmount
ORDER BY h.ClaimID;
GO
