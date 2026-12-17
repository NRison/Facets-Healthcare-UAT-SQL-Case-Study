/*
FACETS-STYLE UAT LAB - SETUP
WARNING: Drops and recreates Facets_UAT_Lab if it exists.
Run only in a local practice environment. All records are fictional.
*/
USE master;
GO
IF DB_ID(N'Facets_UAT_Lab') IS NOT NULL
BEGIN
    ALTER DATABASE Facets_UAT_Lab SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE Facets_UAT_Lab;
END;
GO
CREATE DATABASE Facets_UAT_Lab;
GO
USE Facets_UAT_Lab;
GO

CREATE TABLE dbo.PlanReference (
 PlanID INT PRIMARY KEY, PlanCode VARCHAR(20) NOT NULL UNIQUE,
 PlanName VARCHAR(100) NOT NULL, GroupCode VARCHAR(20) NOT NULL
);
CREATE TABLE dbo.Member (
 MemberID VARCHAR(20) PRIMARY KEY, FirstName VARCHAR(50) NOT NULL,
 LastName VARCHAR(50) NOT NULL, DateOfBirth DATE NOT NULL,
 MemberStatus VARCHAR(20) NOT NULL CHECK (MemberStatus IN ('Active','Inactive','Pending'))
);
CREATE TABLE dbo.Enrollment (
 EnrollmentID INT PRIMARY KEY, MemberID VARCHAR(20) NOT NULL,
 PlanID INT NOT NULL, EffectiveDate DATE NOT NULL, TermDate DATE NULL,
 EnrollmentStatus VARCHAR(20) NOT NULL CHECK (EnrollmentStatus IN ('Active','Pending','Terminated')),
 CONSTRAINT FK_Enrollment_Member FOREIGN KEY (MemberID) REFERENCES dbo.Member(MemberID),
 CONSTRAINT FK_Enrollment_Plan FOREIGN KEY (PlanID) REFERENCES dbo.PlanReference(PlanID),
 CONSTRAINT CK_Enrollment_Dates CHECK (TermDate IS NULL OR TermDate >= EffectiveDate)
);
CREATE TABLE dbo.Provider (
 ProviderID VARCHAR(20) PRIMARY KEY, ProviderName VARCHAR(100) NOT NULL,
 NPI CHAR(10) NOT NULL UNIQUE, ProviderType VARCHAR(30) NOT NULL,
 NetworkStatus VARCHAR(20) NOT NULL CHECK (NetworkStatus IN ('In Network','Out of Network','Inactive'))
);
CREATE TABLE dbo.ClaimHeader (
 ClaimID VARCHAR(20) PRIMARY KEY, MemberID VARCHAR(20) NOT NULL,
 ProviderID VARCHAR(20) NOT NULL, ServiceDate DATE NOT NULL,
 ClaimAmount DECIMAL(12,2) NOT NULL CHECK (ClaimAmount >= 0),
 ClaimStatus VARCHAR(20) NOT NULL CHECK (ClaimStatus IN ('Received','Pending','Paid','Denied')),
 ClaimControlNumber VARCHAR(30) NOT NULL UNIQUE,
 CONSTRAINT FK_Claim_Member FOREIGN KEY (MemberID) REFERENCES dbo.Member(MemberID),
 CONSTRAINT FK_Claim_Provider FOREIGN KEY (ProviderID) REFERENCES dbo.Provider(ProviderID)
);
CREATE TABLE dbo.ClaimLine (
 ClaimLineID INT PRIMARY KEY, ClaimID VARCHAR(20) NOT NULL,
 LineNumber INT NOT NULL, ProcedureCode VARCHAR(10) NOT NULL,
 Units INT NOT NULL CHECK (Units > 0), LineAmount DECIMAL(12,2) NOT NULL CHECK (LineAmount >= 0),
 CONSTRAINT FK_ClaimLine_Header FOREIGN KEY (ClaimID) REFERENCES dbo.ClaimHeader(ClaimID),
 CONSTRAINT UQ_Claim_Line UNIQUE (ClaimID, LineNumber)
);
-- Simplified selected fields from an 834 workflow; not a raw X12 parser.
CREATE TABLE dbo.EDI834_Staging (
 TransactionID VARCHAR(20) PRIMARY KEY, MemberID VARCHAR(20) NULL,
 FirstName VARCHAR(50) NULL, LastName VARCHAR(50) NULL,
 PlanCode VARCHAR(20) NULL, GroupCode VARCHAR(20) NULL,
 EffectiveDate DATE NULL, TermDate DATE NULL,
 RelationshipCode VARCHAR(10) NULL, TransactionType VARCHAR(10) NOT NULL,
 ProcessingStatus VARCHAR(20) NOT NULL DEFAULT 'Received'
);
-- Simplified selected fields from an 837 workflow; not a raw X12 parser.
CREATE TABLE dbo.EDI837_Staging (
 StagingClaimID VARCHAR(20) PRIMARY KEY, ClaimControlNumber VARCHAR(30) NOT NULL,
 MemberID VARCHAR(20) NULL, ProviderNPI CHAR(10) NULL, ServiceDate DATE NULL,
 HeaderTotal DECIMAL(12,2) NULL, LineTotal DECIMAL(12,2) NULL,
 ProcessingStatus VARCHAR(20) NOT NULL DEFAULT 'Received'
);

INSERT INTO dbo.PlanReference VALUES
(1,'PPO100','Example Preferred Provider Plan','GRP200'),
(2,'HMO200','Example Health Maintenance Plan','GRP300');

INSERT INTO dbo.Member VALUES
('MEM1001','Avery','Taylor','1988-04-12','Active'),
('MEM1002','Jordan','Morgan','1992-09-23','Active'),
('MEM1003','Casey','Reed','1979-02-08','Active'),
('MEM1004','Riley','Brooks','1985-11-19','Inactive'),
('MEM1005','Quinn','Parker','1996-06-30','Pending');

INSERT INTO dbo.Enrollment VALUES
(10001,'MEM1001',1,'2027-01-01',NULL,'Active'),
(10002,'MEM1002',2,'2026-01-01','2026-12-31','Terminated'),
(10003,'MEM1003',1,'2027-01-01','2027-12-31','Active'),
(10004,'MEM1004',1,'2025-01-01','2025-12-31','Terminated'),
(10005,'MEM1005',2,'2027-03-01',NULL,'Pending');

INSERT INTO dbo.Provider VALUES
('PROV500','Northstar Family Practice','1234567893','Primary Care','In Network'),
('PROV501','Metro Cardiology Group','1098765432','Specialist','In Network'),
('PROV502','Harbor Imaging Center','1112223334','Imaging','Out of Network'),
('PROV503','Pine Street Pediatrics','2223334445','Primary Care','Inactive');

INSERT INTO dbo.ClaimHeader VALUES
('CLM7001','MEM1001','PROV500','2027-01-10',150.00,'Received','CCN-7001'),
('CLM7002','MEM1001','PROV501','2027-01-12',225.00,'Pending','CCN-7002'),
('CLM7003','MEM1003','PROV502','2027-02-03',310.00,'Paid','CCN-7003'),
('CLM7004','MEM1004','PROV500','2025-06-15',95.00,'Denied','CCN-7004');

INSERT INTO dbo.ClaimLine VALUES
(1,'CLM7001',1,'99213',1,100.00),(2,'CLM7001',2,'80053',1,50.00),
(3,'CLM7002',1,'93000',1,225.00),(4,'CLM7003',1,'71020',1,200.00),
(5,'CLM7003',2,'85025',1,110.00),(6,'CLM7004',1,'99214',1,95.00);

INSERT INTO dbo.EDI834_Staging
(TransactionID,MemberID,FirstName,LastName,PlanCode,GroupCode,EffectiveDate,TermDate,RelationshipCode,TransactionType)
VALUES
('834-001','MEM2001','Sam','Rivera','PPO100','GRP200','2027-01-01',NULL,'18','ADD'),
('834-002','MEM1001','Avery','Taylor','PPO100','GRP200','2027-01-01',NULL,'18','ADD'),
('834-003',NULL,'Lee','Sample','PPO100','GRP200','2027-01-01',NULL,'18','ADD'),
('834-004','MEM2004','Dana','Sample','PPO100','GRP200','2027-05-01','2027-04-30','18','ADD'),
('834-005','MEM2005','Robin','Sample','BAD999','GRP999','2027-01-01',NULL,'18','ADD');

INSERT INTO dbo.EDI837_Staging
(StagingClaimID,ClaimControlNumber,MemberID,ProviderNPI,ServiceDate,HeaderTotal,LineTotal)
VALUES
('837-001','STG-CCN-001','MEM1001','1234567893','2027-01-10',150.00,150.00),
('837-002','STG-CCN-002','MEM9999','1234567893','2027-01-10',125.00,125.00),
('837-003','STG-CCN-003','MEM1001','9999999999','2027-01-10',125.00,125.00),
('837-004','CCN-7001','MEM1001','1234567893','2027-01-10',150.00,150.00),
('837-005','STG-CCN-005','MEM1001','1234567893','2027-01-10',200.00,150.00);

PRINT 'Facets_UAT_Lab created and synthetic data inserted successfully.';
GO



USE Facets_UAT_Lab;
GO

SELECT TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;


SELECT
    m.MemberID,
    m.FirstName,
    m.LastName,
    e.EnrollmentStatus,
    e.EffectiveDate,
    e.TerminationDate
FROM dbo.Member AS m
INNER JOIN dbo.Enrollment AS e
    ON m.MemberID = e.MemberID;



  

SELECT
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'Enrollment'
ORDER BY ORDINAL_POSITION;





SELECT
    m.MemberID,
    m.FirstName,
    m.LastName,
    e.EnrollmentStatus,
    e.EffectiveDate,
    e.TermDate AS TerminationDate
FROM dbo.Member AS m
INNER JOIN dbo.Enrollment AS e
    ON m.MemberID = e.MemberID;




    SELECT
    m.MemberID,
    m.FirstName,
    m.LastName,
    e.EnrollmentStatus,
    e.EffectiveDate,
    e.TermDate AS TerminationDate
FROM dbo.Member AS m
INNER JOIN dbo.Enrollment AS e
    ON m.MemberID = e.MemberID
WHERE e.EnrollmentStatus = 'Active';



SELECT
    m.MemberID,
    m.FirstName,
    m.LastName,
    e.EnrollmentStatus,
    e.EffectiveDate,
    e.TermDate AS TerminationDate
FROM dbo.Member AS m
INNER JOIN dbo.Enrollment AS e
    ON m.MemberID = e.MemberID
WHERE e.EnrollmentStatus = 'Terminated';



SELECT
    m.MemberID,
    m.FirstName,
    m.LastName,
    e.EnrollmentStatus,
    e.EffectiveDate,
    e.TermDate AS TerminationDate
FROM dbo.Member AS m
INNER JOIN dbo.Enrollment AS e
    ON m.MemberID = e.MemberID
WHERE e.EnrollmentStatus = 'Pending';


SELECT
    EnrollmentStatus,
    COUNT(*) AS TotalEnrollments
FROM dbo.Enrollment
GROUP BY EnrollmentStatus
ORDER BY TotalEnrollments DESC;




SELECT
    EnrollmentID,
    MemberID,
    EnrollmentStatus,
    EffectiveDate,
    TermDate AS TerminationDate
FROM dbo.Enrollment
WHERE
    (EnrollmentStatus = 'Active'
        AND TermDate IS NOT NULL)
    OR
    (EnrollmentStatus = 'Terminated'
        AND TermDate IS NULL);




SELECT
    EnrollmentID,
    MemberID,
    EnrollmentStatus,
    EffectiveDate,
    TermDate AS TerminationDate
FROM dbo.Enrollment
WHERE TermDate < EffectiveDate;



SELECT
    e.EnrollmentID,
    e.MemberID
FROM dbo.Enrollment AS e
LEFT JOIN dbo.Member AS m
    ON e.MemberID = m.MemberID
WHERE m.MemberID IS NULL;




SELECT
    MemberID,
    EffectiveDate,
    COUNT(*) AS DuplicateCount
FROM dbo.Enrollment
GROUP BY
    MemberID,
    EffectiveDate
HAVING COUNT(*) > 1;

SELECT
    EnrollmentID,
    MemberID,
    EnrollmentStatus,
    EffectiveDate,
    TermDate
FROM dbo.Enrollment
WHERE
    (EnrollmentStatus = 'Active'
        AND TermDate IS NOT NULL)
    OR
    (EnrollmentStatus = 'Terminated'
        AND TermDate IS NULL);


SELECT DB_NAME() AS CurrentDatabase;

USE Facets_UAT_Lab;
GO

USE Facets_UAT_Lab;
GO

SELECT TABLE_SCHEMA, TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_NAME = 'Enrollment';


USE Facets_UAT_Lab;
GO

SELECT
    EnrollmentID,
    MemberID,
    EnrollmentStatus,
    EffectiveDate,
    TermDate
FROM dbo.Enrollment
WHERE
    (EnrollmentStatus = 'Active'
        AND TermDate IS NOT NULL)
    OR
    (EnrollmentStatus = 'Terminated'
        AND TermDate IS NULL);

USE Facets_UAT_Lab;
GO

SELECT
    e.EnrollmentID,
    e.MemberID,
    m.FirstName,
    m.LastName,
    e.PlanID,
    e.EnrollmentStatus,
    e.EffectiveDate,
    e.TermDate
FROM dbo.Enrollment AS e
INNER JOIN dbo.Member AS m
    ON e.MemberID = m.MemberID
WHERE e.EnrollmentID = 10003;

SELECT
    EnrollmentID,
    MemberID,
    PlanID,
    EnrollmentStatus,
    EffectiveDate,
    TermDate
FROM dbo.Enrollment
ORDER BY MemberID;


USE Facets_UAT_Lab;
GO

SELECT
    EnrollmentID,
    MemberID,
    EnrollmentStatus,
    EffectiveDate,
    TermDate,
    
    CASE
        WHEN EnrollmentStatus = 'Active'
             AND TermDate IS NOT NULL
             AND TermDate >= CAST(GETDATE() AS DATE)
            THEN 'Future Termination - Review'

        WHEN EnrollmentStatus = 'Active'
             AND TermDate IS NOT NULL
            THEN 'Potential Status Mismatch'

        WHEN EnrollmentStatus = 'Terminated'
             AND TermDate IS NULL
            THEN 'Missing Termination Date'

        ELSE 'No Exception Detected'
    END AS ValidationResult

FROM dbo.Enrollment;


USE Facets_UAT_Lab;
GO

SELECT
    c.ClaimID,
    c.MemberID,
    c.ProviderID
FROM dbo.ClaimHeader AS c
LEFT JOIN dbo.Provider AS p
    ON c.ProviderID = p.ProviderID
WHERE p.ProviderID IS NULL;

USE Facets_UAT_Lab;
GO

SELECT
    h.ClaimID,
    h.HeaderTotal,
    SUM(l.LineAmount) AS CalculatedLineTotal
FROM dbo.ClaimHeader AS h
INNER JOIN dbo.ClaimLine AS l
    ON h.ClaimID = l.ClaimID
GROUP BY
    h.ClaimID,
    h.HeaderTotal
HAVING h.HeaderTotal <> SUM(l.LineAmount);


USE Facets_UAT_Lab;
GO

SELECT
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'ClaimHeader'
ORDER BY ORDINAL_POSITION;


SELECT
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'ClaimLine'
ORDER BY ORDINAL_POSITION;


SELECT
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'ClaimHeader'
ORDER BY ORDINAL_POSITION;



SELECT
    h.ClaimID,
    h.ClaimAmount AS HeaderAmount,
    SUM(l.LineAmount) AS CalculatedLineTotal,

    CASE
        WHEN h.ClaimAmount = SUM(l.LineAmount)
            THEN 'PASS - Amounts Match'
        ELSE 'FAIL - Amount Mismatch'
    END AS ReconciliationResult

FROM dbo.ClaimHeader AS h

INNER JOIN dbo.ClaimLine AS l
    ON h.ClaimID = l.ClaimID

GROUP BY
    h.ClaimID,
    h.ClaimAmount

ORDER BY
    h.ClaimID;


UPDATE dbo.ClaimLine
SET LineAmount = 100.00
WHERE ClaimID = 'CLM7001'
AND LineNumber = 1;

USE Facets_UAT_Lab;
GO

SELECT
    ClaimID,
    LineNumber,
    LineAmount
FROM dbo.ClaimLine
WHERE ClaimID = 'CLM7001'
ORDER BY LineNumber;

SELECT
    h.ClaimID,
    h.ClaimAmount AS HeaderAmount,
    SUM(l.LineAmount) AS CalculatedLineTotal,

    CASE
        WHEN h.ClaimAmount = SUM(l.LineAmount)
            THEN 'PASS - Amounts Match'
        ELSE 'FAIL - Amount Mismatch'
    END AS ReconciliationResult

FROM dbo.ClaimHeader AS h

INNER JOIN dbo.ClaimLine AS l
    ON h.ClaimID = l.ClaimID

UPDATE dbo.ClaimLine
SET LineAmount = 125.00
WHERE ClaimID = 'CLM7001'
AND LineNumber = 1;

SELECT
    h.ClaimID,
    h.ClaimAmount AS HeaderAmount,
    SUM(l.LineAmount) AS CalculatedLineTotal,

    CASE
        WHEN h.ClaimAmount = SUM(l.LineAmount)
            THEN 'PASS - Amounts Match'
        ELSE 'FAIL - Amount Mismatch'
    END AS ReconciliationResult

FROM dbo.ClaimHeader AS h

INNER JOIN dbo.ClaimLine AS l
    ON h.ClaimID = l.ClaimID

GROUP BY
    h.ClaimID,
    h.ClaimAmount

ORDER BY
    h.ClaimID;

GROUP BY
    h.ClaimID,
    h.ClaimAmount

ORDER BY
    h.ClaimID;


UPDATE dbo.ClaimLine
SET LineAmount = 100.00
WHERE ClaimID = 'CLM7001'
AND LineNumber = 1;

SELECT
    h.ClaimID,
    h.ClaimAmount AS HeaderAmount,
    SUM(l.LineAmount) AS CalculatedLineTotal,

    CASE
        WHEN h.ClaimAmount = SUM(l.LineAmount)
            THEN 'PASS - Amounts Match'
        ELSE 'FAIL - Amount Mismatch'
    END AS ReconciliationResult

FROM dbo.ClaimHeader AS h

INNER JOIN dbo.ClaimLine AS l
    ON h.ClaimID = l.ClaimID

GROUP BY
    h.ClaimID,
    h.ClaimAmount

ORDER BY
    h.ClaimID;


SELECT
    h.ClaimID,
    h.ClaimAmount,
    l.ClaimLineID,
    l.LineAmount
FROM dbo.ClaimHeader AS h
LEFT JOIN dbo.ClaimLine AS l
    ON h.ClaimID = l.ClaimID
WHERE l.ClaimID IS NULL;


SELECT
    ClaimID,
    LineNumber,
    COUNT(*) AS DuplicateCount
FROM dbo.ClaimLine
GROUP BY
    ClaimID,
    LineNumber
HAVING COUNT(*) > 1;

SELECT
    ClaimID,
    LineNumber,
    ProcedureCode,
    Units,
    LineAmount
FROM dbo.ClaimLine
WHERE LineAmount <= 0;


SELECT
    ClaimID,
    LineNumber,
    ProcedureCode,
    Units,
    LineAmount
FROM dbo.ClaimLine
WHERE ProcedureCode IS NULL
   OR LTRIM(RTRIM(ProcedureCode)) = '';



SELECT
    ClaimID,
    LineNumber,
    ProcedureCode,
    Units,
    LineAmount
FROM dbo.ClaimLine
WHERE Units <= 0;


SELECT
    c.ClaimID,
    c.MemberID
FROM dbo.ClaimHeader AS c
LEFT JOIN dbo.Member AS m
    ON c.MemberID = m.MemberID
WHERE m.MemberID IS NULL;


SELECT
    c.ClaimID,
    c.ProviderID
FROM dbo.ClaimHeader AS c
LEFT JOIN dbo.Provider AS p
    ON c.ProviderID = p.ProviderID
WHERE p.ProviderID IS NULL;


USE Facets_UAT_Lab;
GO

SELECT DISTINCT
    ClaimStatus
FROM dbo.ClaimHeader
ORDER BY ClaimStatus;


SELECT
    ClaimStatus,
    COUNT(*) AS TotalClaims
FROM dbo.ClaimHeader
GROUP BY ClaimStatus
ORDER BY TotalClaims DESC;


SELECT
    ClaimID,
    ClaimStatus
FROM dbo.ClaimHeader
WHERE ClaimStatus IS NULL
    OR LTRIM(RTRIM(ClaimStatus)) = ''
    OR ClaimStatus NOT IN ('Paid', 'Pending', 'Denied');


SELECT
    ClaimID,
    ClaimStatus,

    CASE
        WHEN ClaimStatus IS NULL
            THEN 'FAIL - Missing Status'

        WHEN LTRIM(RTRIM(ClaimStatus)) = ''
            THEN 'FAIL - Blank Status'

        WHEN ClaimStatus NOT IN
            ('Paid', 'Pending', 'Denied')
            THEN 'FAIL - Invalid Status'

        ELSE 'PASS - Valid Status'
    END AS ValidationResult

FROM dbo.ClaimHeader;



UPDATE dbo.ClaimHeader
SET ClaimStatus = 'Pending'
WHERE ClaimID = 'CLM7001';

SELECT
    ClaimID,
    ClaimStatus
FROM dbo.ClaimHeader
WHERE ClaimID = 'CLM7001';


SELECT
    ClaimID,
    ClaimStatus,

    CASE
        WHEN ClaimStatus IS NULL
            THEN 'FAIL - Missing Status'

        WHEN LTRIM(RTRIM(ClaimStatus)) = ''
            THEN 'FAIL - Blank Status'

        WHEN ClaimStatus NOT IN
            ('Paid', 'Pending', 'Denied')
            THEN 'FAIL - Invalid Status'

        ELSE 'PASS - Valid Status'
    END AS ValidationResult

FROM dbo.ClaimHeader;


USE Facets_UAT_Lab;
GO

SELECT
    EnrollmentID,
    MemberID,
    PlanID,
    EnrollmentStatus,
    EffectiveDate,
    TermDate
FROM dbo.Enrollment
ORDER BY MemberID;


SELECT
    EnrollmentID,
    MemberID,
    EnrollmentStatus,
    EffectiveDate,

    CASE
        WHEN EffectiveDate IS NULL
            THEN 'FAIL - Missing Effective Date'

        WHEN EffectiveDate > CAST(GETDATE() AS DATE)
            THEN 'REVIEW - Future Effective Date'

        ELSE 'PASS - Effective Date Reached'
    END AS ValidationResult

FROM dbo.Enrollment
ORDER BY EffectiveDate;



SELECT
    EnrollmentID,
    MemberID,
    EnrollmentStatus,
    EffectiveDate,
    TermDate,

    CASE
        WHEN EnrollmentStatus = 'Active'
             AND TermDate IS NOT NULL
            THEN 'FAIL - Active With Termination Date'

        WHEN EnrollmentStatus = 'Terminated'
             AND TermDate IS NULL
            THEN 'FAIL - Terminated Without Date'

SELECT
    c.ClaimID,
    c.MemberID,
    e.EnrollmentID,
    e.EnrollmentStatus,
    e.EffectiveDate,
    e.TermDate

FROM dbo.ClaimHeader AS c

LEFT JOIN dbo.Enrollment AS e
    ON c.MemberID = e.MemberID

ORDER BY c.ClaimID;

        WHEN EnrollmentStatus = 'Pending'
             AND TermDate IS NOT NULL
            THEN 'FAIL - Pending With Termination Date'

        ELSE 'PASS - Status And Date Consistent'
    END AS ValidationResult

FROM dbo.Enrollment;



SELECT
    c.ClaimID,
    c.MemberID,
    c.ServiceDate,
    e.EnrollmentStatus,
    e.EffectiveDate,
    e.TermDate,

    CASE
        WHEN e.MemberID IS NULL
            THEN 'FAIL - No Enrollment Found'

        WHEN c.ServiceDate < e.EffectiveDate
            THEN 'FAIL - Before Coverage'

        WHEN e.TermDate IS NOT NULL
             AND c.ServiceDate > e.TermDate
            THEN 'FAIL - After Termination'

        WHEN e.EnrollmentStatus = 'Pending'
            THEN 'REVIEW - Pending Enrollment'

        ELSE 'PASS - Coverage Valid'
    END AS EligibilityResult

FROM dbo.ClaimHeader AS c

LEFT JOIN dbo.Enrollment AS e
    ON c.MemberID = e.MemberID

ORDER BY c.ClaimID;


USE Facets_UAT_Lab;
GO

SELECT
    c.ClaimID,
    c.MemberID,
    m.FirstName,
    m.LastName,
    c.ProviderID,
    p.ProviderName,
    c.ServiceDate,
    c.ClaimAmount,
    c.ClaimStatus,
    e.EnrollmentStatus

FROM dbo.ClaimHeader AS c

LEFT JOIN dbo.Member AS m
    ON c.MemberID = m.MemberID

LEFT JOIN dbo.Provider AS p
    ON c.ProviderID = p.ProviderID

LEFT JOIN dbo.Enrollment AS e
    ON c.MemberID = e.MemberID

ORDER BY c.ClaimID;


SELECT
    c.ClaimID,
    c.MemberID,
    c.ProviderID,

    CASE
        WHEN m.MemberID IS NULL
            THEN 'FAIL - Missing Member'

        WHEN p.ProviderID IS NULL
            THEN 'FAIL - Missing Provider'

        ELSE 'PASS - Relationships Valid'
    END AS ValidationResult

FROM dbo.ClaimHeader AS c

LEFT JOIN dbo.Member AS m
    ON c.MemberID = m.MemberID

LEFT JOIN dbo.Provider AS p
    ON c.ProviderID = p.ProviderID

ORDER BY c.ClaimID;


SELECT
    h.ClaimID,
    h.ClaimAmount AS HeaderAmount,
    SUM(l.LineAmount) AS CalculatedLineTotal,

    CASE
        WHEN h.ClaimAmount = SUM(l.LineAmount)
            THEN 'PASS - Amounts Match'

        ELSE 'FAIL - Amount Mismatch'
    END AS ValidationResult

FROM dbo.ClaimHeader AS h

INNER JOIN dbo.ClaimLine AS l
    ON h.ClaimID = l.ClaimID

GROUP BY
    h.ClaimID,
    h.ClaimAmount

ORDER BY h.ClaimID;


SELECT
    c.ClaimID,
    c.MemberID,
    c.ProviderID,
    c.ClaimStatus,
    c.ClaimAmount,

    CASE
        WHEN m.MemberID IS NULL
            THEN 'FAIL - Missing Member'

        WHEN p.ProviderID IS NULL
            THEN 'FAIL - Missing Provider'

        WHEN c.ClaimStatus NOT IN
             ('Paid', 'Pending', 'Denied')
            THEN 'FAIL - Invalid Claim Status'

        WHEN c.ClaimAmount IS NULL
             OR c.ClaimAmount <= 0
            THEN 'FAIL - Invalid Claim Amount'

        ELSE 'PASS - No Exception Detected'
    END AS ValidationResult

FROM dbo.ClaimHeader AS c

LEFT JOIN dbo.Member AS m
    ON c.MemberID = m.MemberID

LEFT JOIN dbo.Provider AS p
    ON c.ProviderID = p.ProviderID

ORDER BY c.ClaimID;



SELECT
    ClaimStatus,

    COUNT(*) AS TotalClaims,

    SUM(ClaimAmount) AS TotalClaimAmount,

    AVG(ClaimAmount) AS AverageClaimAmount,

    MIN(ClaimAmount) AS MinimumClaimAmount,

    MAX(ClaimAmount) AS MaximumClaimAmount

FROM dbo.ClaimHeader

GROUP BY ClaimStatus

ORDER BY TotalClaims DESC;