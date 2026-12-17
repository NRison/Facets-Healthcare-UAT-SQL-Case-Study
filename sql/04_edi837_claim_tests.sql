/* SCRIPT 04 - SIMPLIFIED EDI 837 VALIDATION; structured staging, not raw X12 parsing. */
USE Facets_UAT_Lab;
GO
-- TEST 13: Inspect staged claims.
SELECT * FROM dbo.EDI837_Staging ORDER BY StagingClaimID;
GO
-- TEST 14: Member exists.
SELECT s.StagingClaimID,s.MemberID,
CASE WHEN EXISTS (SELECT 1 FROM dbo.Member m WHERE m.MemberID=s.MemberID)
 THEN 'PASS - MEMBER FOUND' ELSE 'FAIL - MEMBER NOT FOUND' END AS TestResult
FROM dbo.EDI837_Staging s ORDER BY s.StagingClaimID;
GO
-- TEST 15: Provider NPI exists.
SELECT s.StagingClaimID,s.ProviderNPI,
CASE WHEN EXISTS (SELECT 1 FROM dbo.Provider p WHERE p.NPI=s.ProviderNPI)
 THEN 'PASS - PROVIDER FOUND' ELSE 'FAIL - PROVIDER NPI NOT FOUND' END AS TestResult
FROM dbo.EDI837_Staging s ORDER BY s.StagingClaimID;
GO
-- TEST 16: Duplicate claim control number.
SELECT s.StagingClaimID,s.ClaimControlNumber,
CASE WHEN EXISTS (SELECT 1 FROM dbo.ClaimHeader c WHERE c.ClaimControlNumber=s.ClaimControlNumber)
 THEN 'FAIL - DUPLICATE CLAIM CONTROL NUMBER'
 ELSE 'PASS - NO EXISTING CLAIM MATCH' END AS TestResult
FROM dbo.EDI837_Staging s ORDER BY s.StagingClaimID;
GO
-- TEST 17: Header total and line total.
SELECT StagingClaimID,HeaderTotal,LineTotal,
CASE WHEN HeaderTotal IS NULL OR LineTotal IS NULL THEN 'FAIL - AMOUNT MISSING'
 WHEN HeaderTotal=LineTotal THEN 'PASS - TOTALS MATCH'
 ELSE 'FAIL - HEADER/LINE TOTAL MISMATCH' END AS TestResult
FROM dbo.EDI837_Staging ORDER BY StagingClaimID;
GO
-- TEST 18: Service date and active coverage.
SELECT s.StagingClaimID,s.MemberID,s.ServiceDate,
CASE WHEN s.ServiceDate IS NULL THEN 'FAIL - SERVICE DATE MISSING'
 WHEN NOT EXISTS (SELECT 1 FROM dbo.Enrollment e WHERE e.MemberID=s.MemberID
  AND e.EffectiveDate<=s.ServiceDate AND (e.TermDate IS NULL OR e.TermDate>=s.ServiceDate)
  AND e.EnrollmentStatus='Active')
 THEN 'FAIL - NO ACTIVE COVERAGE ON SERVICE DATE'
 ELSE 'PASS - ACTIVE COVERAGE FOUND' END AS TestResult
FROM dbo.EDI837_Staging s ORDER BY s.StagingClaimID;
GO
-- TEST 19: Combined 837 outcome.
SELECT s.StagingClaimID,
CASE
 WHEN s.MemberID IS NULL OR NOT EXISTS (SELECT 1 FROM dbo.Member m WHERE m.MemberID=s.MemberID)
 THEN 'REJECT - MEMBER NOT FOUND'
 WHEN s.ProviderNPI IS NULL OR NOT EXISTS (SELECT 1 FROM dbo.Provider p WHERE p.NPI=s.ProviderNPI)
 THEN 'REJECT - PROVIDER NOT FOUND'
 WHEN s.ServiceDate IS NULL THEN 'REJECT - SERVICE DATE MISSING'
 WHEN NOT EXISTS (SELECT 1 FROM dbo.Enrollment e WHERE e.MemberID=s.MemberID
  AND e.EffectiveDate<=s.ServiceDate AND (e.TermDate IS NULL OR e.TermDate>=s.ServiceDate)
  AND e.EnrollmentStatus='Active')
 THEN 'REJECT - NO ACTIVE COVERAGE'
 WHEN EXISTS (SELECT 1 FROM dbo.ClaimHeader c WHERE c.ClaimControlNumber=s.ClaimControlNumber)
 THEN 'REVIEW - DUPLICATE CLAIM CONTROL NUMBER'
 WHEN s.HeaderTotal IS NULL OR s.LineTotal IS NULL THEN 'REJECT - CLAIM TOTAL MISSING'
 WHEN s.HeaderTotal<>s.LineTotal THEN 'REJECT - CLAIM TOTAL MISMATCH'
 ELSE 'PASS - READY FOR NEXT VALIDATION STAGE' END AS ValidationOutcome
FROM dbo.EDI837_Staging s ORDER BY s.StagingClaimID;
GO
