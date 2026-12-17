/* SCRIPT 03 - SIMPLIFIED EDI 834 VALIDATION; structured staging, not raw X12 parsing. */
USE Facets_UAT_Lab;
GO
-- TEST 07: Inspect staged transactions.
SELECT * FROM dbo.EDI834_Staging ORDER BY TransactionID;
GO
-- TEST 08: Required member identifier.
SELECT TransactionID,MemberID,
CASE WHEN NULLIF(LTRIM(RTRIM(MemberID)),'') IS NULL
 THEN 'FAIL - MISSING MEMBER ID' ELSE 'PASS - MEMBER ID PRESENT' END AS TestResult
FROM dbo.EDI834_Staging ORDER BY TransactionID;
GO
-- TEST 09: Plan and group combination.
SELECT s.TransactionID,s.PlanCode,s.GroupCode,
CASE WHEN EXISTS (SELECT 1 FROM dbo.PlanReference p
 WHERE p.PlanCode=s.PlanCode AND p.GroupCode=s.GroupCode)
 THEN 'PASS - PLAN/GROUP FOUND' ELSE 'FAIL - INVALID PLAN/GROUP' END AS TestResult
FROM dbo.EDI834_Staging s ORDER BY s.TransactionID;
GO
-- TEST 10: Effective and termination date range.
SELECT TransactionID,EffectiveDate,TermDate,
CASE WHEN EffectiveDate IS NULL THEN 'FAIL - EFFECTIVE DATE MISSING'
 WHEN TermDate IS NOT NULL AND TermDate<EffectiveDate THEN 'FAIL - TERM DATE BEFORE EFFECTIVE DATE'
 ELSE 'PASS - DATE RANGE VALID' END AS TestResult
FROM dbo.EDI834_Staging ORDER BY TransactionID;
GO
-- TEST 11: Potential duplicate enrollment against existing member/plan/effective date.
SELECT s.TransactionID,s.MemberID,s.PlanCode,s.EffectiveDate,
CASE WHEN EXISTS (SELECT 1 FROM dbo.Enrollment e JOIN dbo.PlanReference p ON p.PlanID=e.PlanID
 WHERE e.MemberID=s.MemberID AND p.PlanCode=s.PlanCode AND e.EffectiveDate=s.EffectiveDate)
 THEN 'FAIL - POSSIBLE DUPLICATE ENROLLMENT'
 ELSE 'PASS - NO MATCHING ENROLLMENT FOUND' END AS TestResult
FROM dbo.EDI834_Staging s ORDER BY s.TransactionID;
GO
-- TEST 12: Combined 834 outcome.
SELECT s.TransactionID,
CASE
 WHEN NULLIF(LTRIM(RTRIM(s.MemberID)),'') IS NULL THEN 'REJECT - MISSING MEMBER ID'
 WHEN NOT EXISTS (SELECT 1 FROM dbo.PlanReference p WHERE p.PlanCode=s.PlanCode AND p.GroupCode=s.GroupCode)
 THEN 'REJECT - INVALID PLAN/GROUP'
 WHEN s.EffectiveDate IS NULL THEN 'REJECT - MISSING EFFECTIVE DATE'
 WHEN s.TermDate IS NOT NULL AND s.TermDate<s.EffectiveDate THEN 'REJECT - INVALID DATE RANGE'
 WHEN EXISTS (SELECT 1 FROM dbo.Enrollment e JOIN dbo.PlanReference p ON p.PlanID=e.PlanID
 WHERE e.MemberID=s.MemberID AND p.PlanCode=s.PlanCode AND e.EffectiveDate=s.EffectiveDate)
 THEN 'REVIEW - POSSIBLE DUPLICATE'
 ELSE 'PASS - READY FOR NEXT VALIDATION STAGE' END AS ValidationOutcome
FROM dbo.EDI834_Staging s ORDER BY s.TransactionID;
GO
