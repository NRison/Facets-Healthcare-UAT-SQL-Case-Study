/* SCRIPT 08 - COMBINED UAT TESTING AND FINAL REPORT (LESSON 13)
   Four related synthetic tables are combined for operational QA reporting.
*/
USE Facets_UAT_Lab;
GO

-- TEST 40: Combined claims overview.
SELECT c.ClaimID, c.MemberID, m.FirstName, m.LastName,
       c.ProviderID, p.ProviderName, c.ServiceDate,
       c.ClaimAmount, c.ClaimStatus, e.EnrollmentStatus
FROM dbo.ClaimHeader AS c
LEFT JOIN dbo.Member AS m ON c.MemberID = m.MemberID
LEFT JOIN dbo.Provider AS p ON c.ProviderID = p.ProviderID
LEFT JOIN dbo.Enrollment AS e ON c.MemberID = e.MemberID
ORDER BY c.ClaimID;
GO

-- TEST 41: Validate member and provider relationships.
SELECT c.ClaimID, c.MemberID, c.ProviderID,
    CASE
        WHEN m.MemberID IS NULL THEN 'FAIL - Missing Member'
        WHEN p.ProviderID IS NULL THEN 'FAIL - Missing Provider'
        ELSE 'PASS - Relationships Valid'
    END AS ValidationResult
FROM dbo.ClaimHeader AS c
LEFT JOIN dbo.Member AS m ON c.MemberID = m.MemberID
LEFT JOIN dbo.Provider AS p ON c.ProviderID = p.ProviderID
ORDER BY c.ClaimID;
GO

-- TEST 42: Reconcile claim header amounts with line totals.
SELECT h.ClaimID, h.ClaimAmount AS HeaderAmount,
       SUM(l.LineAmount) AS CalculatedLineTotal,
    CASE WHEN h.ClaimAmount = SUM(l.LineAmount)
         THEN 'PASS - Amounts Match'
         ELSE 'FAIL - Amount Mismatch'
    END AS ValidationResult
FROM dbo.ClaimHeader AS h
INNER JOIN dbo.ClaimLine AS l ON h.ClaimID = l.ClaimID
GROUP BY h.ClaimID, h.ClaimAmount
ORDER BY h.ClaimID;
GO

-- TEST 43: Combined structural data-quality validation.
-- CASE returns the first matching exception, not every possible exception.
SELECT c.ClaimID, c.MemberID, c.ProviderID, c.ClaimStatus, c.ClaimAmount,
    CASE
        WHEN m.MemberID IS NULL THEN 'FAIL - Missing Member'
        WHEN p.ProviderID IS NULL THEN 'FAIL - Missing Provider'
        WHEN c.ClaimStatus NOT IN ('Paid','Pending','Denied')
            THEN 'FAIL - Invalid Claim Status'
        WHEN c.ClaimAmount IS NULL OR c.ClaimAmount <= 0
            THEN 'FAIL - Invalid Claim Amount'
        ELSE 'PASS - No Exception Detected'
    END AS ValidationResult
FROM dbo.ClaimHeader AS c
LEFT JOIN dbo.Member AS m ON c.MemberID = m.MemberID
LEFT JOIN dbo.Provider AS p ON c.ProviderID = p.ProviderID
ORDER BY c.ClaimID;
GO

-- TEST 44: Final claim summary by status.
SELECT ClaimStatus,
       COUNT(*) AS TotalClaims,
       SUM(ClaimAmount) AS TotalClaimAmount,
       AVG(ClaimAmount) AS AverageClaimAmount,
       MIN(ClaimAmount) AS MinimumClaimAmount,
       MAX(ClaimAmount) AS MaximumClaimAmount
FROM dbo.ClaimHeader
GROUP BY ClaimStatus
ORDER BY TotalClaims DESC;
GO

-- Overall total for the synthetic claim header dataset.
SELECT COUNT(*) AS TotalClaims,
       SUM(ClaimAmount) AS OverallClaimAmount
FROM dbo.ClaimHeader;
GO
