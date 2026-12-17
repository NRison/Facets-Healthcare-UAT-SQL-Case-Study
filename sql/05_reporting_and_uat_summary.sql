/* SCRIPT 05 - REPORTING AND UAT SUMMARY */
USE Facets_UAT_Lab;
GO
-- REPORT 01: Enrollment counts by plan and status.
SELECT p.PlanCode,e.EnrollmentStatus,COUNT(*) AS EnrollmentCount
FROM dbo.Enrollment e JOIN dbo.PlanReference p ON p.PlanID=e.PlanID
GROUP BY p.PlanCode,e.EnrollmentStatus ORDER BY p.PlanCode,e.EnrollmentStatus;
GO
-- REPORT 02: Claim counts and dollar totals by status.
SELECT ClaimStatus,COUNT(*) AS TotalClaims,SUM(ClaimAmount) AS TotalClaimAmount,
AVG(ClaimAmount) AS AverageClaimAmount
FROM dbo.ClaimHeader GROUP BY ClaimStatus ORDER BY TotalClaims DESC;
GO
-- REPORT 03: Claim header vs. sum of claim lines.
SELECT h.ClaimID,h.ClaimAmount,SUM(l.LineAmount) AS CalculatedLineTotal,
CASE WHEN h.ClaimAmount=SUM(l.LineAmount) THEN 'PASS - MATCH' ELSE 'FAIL - MISMATCH' END AS ReconciliationResult
FROM dbo.ClaimHeader h JOIN dbo.ClaimLine l ON l.ClaimID=h.ClaimID
GROUP BY h.ClaimID,h.ClaimAmount ORDER BY h.ClaimID;
GO
-- REPORT 04: Provider claim volume.
SELECT p.ProviderID,p.ProviderName,p.NetworkStatus,COUNT(c.ClaimID) AS ClaimCount,
COALESCE(SUM(c.ClaimAmount),0) AS TotalBilled
FROM dbo.Provider p LEFT JOIN dbo.ClaimHeader c ON c.ProviderID=p.ProviderID
GROUP BY p.ProviderID,p.ProviderName,p.NetworkStatus
ORDER BY ClaimCount DESC,p.ProviderID;
GO
-- REPORT 05: Planned test inventory.
SELECT 'Member / eligibility' AS TestArea,6 AS PlannedTestCount
UNION ALL SELECT 'EDI 834 enrollment',6
UNION ALL SELECT 'EDI 837 claims',7
UNION ALL SELECT 'Reporting / reconciliation',4;
GO
