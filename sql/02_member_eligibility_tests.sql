/* SCRIPT 02 - MEMBER AND ELIGIBILITY TESTS */
USE Facets_UAT_Lab;
GO
-- TEST 01: Member demographics and status.
SELECT MemberID,FirstName,LastName,DateOfBirth,MemberStatus
FROM dbo.Member ORDER BY MemberID;
GO
-- TEST 02: Coverage periods with plan details.
SELECT m.MemberID,m.FirstName,m.LastName,p.PlanCode,e.EffectiveDate,e.TermDate,e.EnrollmentStatus
FROM dbo.Member m JOIN dbo.Enrollment e ON e.MemberID=m.MemberID
JOIN dbo.PlanReference p ON p.PlanID=e.PlanID ORDER BY m.MemberID;
GO
-- TEST 03: MEM1001 on 2027-01-10 should be eligible.
DECLARE @M1 VARCHAR(20)='MEM1001', @D1 DATE='2027-01-10';
SELECT @M1 AS MemberID,@D1 AS ServiceDate,
CASE WHEN EXISTS (SELECT 1 FROM dbo.Enrollment WHERE MemberID=@M1
 AND EffectiveDate<=@D1 AND (TermDate IS NULL OR TermDate>=@D1)
 AND EnrollmentStatus='Active')
 THEN 'PASS - ELIGIBLE' ELSE 'FAIL - NOT ELIGIBLE' END AS TestResult;
GO
-- TEST 04: MEM1002 on 2027-01-10 should not be eligible.
DECLARE @M2 VARCHAR(20)='MEM1002', @D2 DATE='2027-01-10';
SELECT @M2 AS MemberID,@D2 AS ServiceDate,
CASE WHEN EXISTS (SELECT 1 FROM dbo.Enrollment WHERE MemberID=@M2
 AND EffectiveDate<=@D2 AND (TermDate IS NULL OR TermDate>=@D2)
 AND EnrollmentStatus='Active')
 THEN 'FAIL - UNEXPECTEDLY ELIGIBLE' ELSE 'PASS - NOT ELIGIBLE' END AS TestResult;
GO
-- TEST 05: Claims without active coverage on their service date.
SELECT c.ClaimID,c.MemberID,c.ServiceDate,c.ClaimAmount,
CASE WHEN EXISTS (SELECT 1 FROM dbo.Enrollment e WHERE e.MemberID=c.MemberID
 AND e.EffectiveDate<=c.ServiceDate AND (e.TermDate IS NULL OR e.TermDate>=c.ServiceDate)
 AND e.EnrollmentStatus='Active')
 THEN 'Coverage found' ELSE 'NO ACTIVE COVERAGE FOUND' END AS EligibilityCheck
FROM dbo.ClaimHeader c ORDER BY c.ClaimID;
GO
-- TEST 06: Members with no enrollment record (no rows expected for supplied seed data).
SELECT m.MemberID,m.FirstName,m.LastName
FROM dbo.Member m LEFT JOIN dbo.Enrollment e ON e.MemberID=m.MemberID
WHERE e.EnrollmentID IS NULL;
GO
