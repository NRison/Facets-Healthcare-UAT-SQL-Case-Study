/* SCRIPT 07 - ENROLLMENT AND ELIGIBILITY VALIDATION (LESSON 12)
   Uses the actual lab column TermDate. TerminationDate is a display alias only.
*/
USE Facets_UAT_Lab;
GO

-- TEST 35: Enrollment baseline.
SELECT EnrollmentID, MemberID, PlanID, EnrollmentStatus, EffectiveDate, TermDate
FROM dbo.Enrollment
ORDER BY MemberID;
GO

-- TEST 36: Effective-date validation relative to the execution date.
SELECT EnrollmentID, MemberID, EnrollmentStatus, EffectiveDate,
    CASE
        WHEN EffectiveDate IS NULL THEN 'FAIL - Missing Effective Date'
        WHEN EffectiveDate > CAST(GETDATE() AS DATE) THEN 'REVIEW - Future Effective Date'
        ELSE 'PASS - Effective Date Reached'
    END AS ValidationResult
FROM dbo.Enrollment
ORDER BY EffectiveDate;
GO

-- TEST 37: Status/termination-date consistency using the simplified lesson rule.
-- An Active row with a future TermDate is flagged for review under this rule;
-- real business rules may permit scheduled future terminations.
SELECT EnrollmentID, MemberID, EnrollmentStatus, EffectiveDate,
       TermDate AS TerminationDate,
    CASE
        WHEN EnrollmentStatus = 'Active' AND TermDate IS NOT NULL
            THEN 'FAIL - Active With Termination Date'
        WHEN EnrollmentStatus = 'Terminated' AND TermDate IS NULL
            THEN 'FAIL - Terminated Without Date'
        WHEN EnrollmentStatus = 'Pending' AND TermDate IS NOT NULL
            THEN 'FAIL - Pending With Termination Date'
        ELSE 'PASS - Status And Date Consistent'
    END AS ValidationResult
FROM dbo.Enrollment
ORDER BY EnrollmentID;
GO

-- TEST 38: Match claims to enrollment records.
SELECT c.ClaimID, c.MemberID, e.EnrollmentID, e.EnrollmentStatus,
       e.EffectiveDate, e.TermDate
FROM dbo.ClaimHeader AS c
LEFT JOIN dbo.Enrollment AS e ON c.MemberID = e.MemberID
ORDER BY c.ClaimID;
GO

-- TEST 39: Check whether service dates fall within the recorded date span.
-- This is a historical date-window check: a terminated member can pass for
-- a service date on/before TermDate. Pending enrollment is marked REVIEW.
SELECT c.ClaimID, c.MemberID, c.ServiceDate,
       e.EnrollmentStatus, e.EffectiveDate, e.TermDate,
    CASE
        WHEN e.MemberID IS NULL THEN 'FAIL - No Enrollment Found'
        WHEN c.ServiceDate < e.EffectiveDate THEN 'FAIL - Before Coverage'
        WHEN e.TermDate IS NOT NULL AND c.ServiceDate > e.TermDate
            THEN 'FAIL - After Termination'
        WHEN e.EnrollmentStatus = 'Pending' THEN 'REVIEW - Pending Enrollment'
        ELSE 'PASS - Coverage Valid'
    END AS EligibilityResult
FROM dbo.ClaimHeader AS c
LEFT JOIN dbo.Enrollment AS e ON c.MemberID = e.MemberID
ORDER BY c.ClaimID;
GO
