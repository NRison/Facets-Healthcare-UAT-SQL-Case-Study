# UAT Test Cases

All data is synthetic. A negative test is considered a **PASS** when the query correctly detects the seeded exception. Run scripts in numerical order and record actual outcomes in `TEST_EXECUTION_LOG.md`.

| Test ID | Area | Scenario | Expected result | Script |
|---|---|---|---|---|
| UAT-001 | Member | Review member records | Five synthetic members | 02 |
| UAT-002 | Enrollment | Review coverage periods and plan details | Member/enrollment/plan relationships display | 02 |
| UAT-003 | Eligibility | MEM1001 on 2027-01-10 | Eligible under active-coverage rule | 02 |
| UAT-004 | Eligibility | MEM1002 on 2027-01-10 | Not eligible; term date is 2026-12-31 | 02 |
| UAT-005 | Claims | Check active coverage on claim service dates | CLM7004 has no *active-status* coverage on service date | 02 |
| UAT-006 | Member | Find members with no enrollment | No rows expected for seed data | 02 |
| UAT-007 | 834 | Inspect staged transactions | Five transactions displayed | 03 |
| UAT-008 | 834 | Missing member ID | 834-003 flagged | 03 |
| UAT-009 | 834 | Invalid plan/group | 834-005 flagged | 03 |
| UAT-010 | 834 | Term date before effective date | 834-004 flagged | 03 |
| UAT-011 | 834 | Existing member/plan/effective-date combination | 834-002 flagged for duplicate review | 03 |
| UAT-012 | 834 | Combined 834 validation | 834-001 passes preliminary checks | 03 |
| UAT-013 | 837 | Inspect staged claims | Five transactions displayed | 04 |
| UAT-014 | 837 | Unknown member | 837-002 rejected | 04 |
| UAT-015 | 837 | Unknown provider NPI | 837-003 rejected | 04 |
| UAT-016 | 837 | Duplicate claim control number | 837-004 flagged | 04 |
| UAT-017 | 837 | Header/line amount mismatch | 837-005 rejected ($200 vs $150) | 04 |
| UAT-018 | 837 | Service date and active coverage | 837-001 passes active-coverage check | 04 |
| UAT-019 | 837 | Combined 837 validation | Valid transaction passes; seeded exceptions reject/flag | 04 |
| UAT-020 | Reporting | Enrollment by plan/status | Grouped counts display | 05 |
| UAT-021 | Reporting | Claims by status | Counts and financial totals display | 05 |
| UAT-022 | Reconciliation | Claim header vs. claim lines | Seeded claim totals reconcile | 05 |
| UAT-023 | Reporting | Provider claim volume | Provider claim counts display | 05 |
| UAT-024 | Claim status | Inspect distinct statuses | Seed data includes Received, Pending, Paid, Denied | 06 |
| UAT-025 | Claim status | Count claims by status | Counts returned by status | 06 |
| UAT-026 | Claim status | Validate allowed status list | Received is flagged under the lesson's accepted list | 06 |
| UAT-027 | Claim status | Correct and retest CLM7001 | CLM7001 updated to Pending and verified | 06 |
| UAT-028 | Claim lines | Duplicate line sequence | No duplicates in seeded data | 06 |
| UAT-029 | Claim lines | Non-positive line amount | No non-positive line amounts in seeded data | 06 |
| UAT-030 | Claim lines | Non-positive units | No non-positive units in seeded data | 06 |
| UAT-031 | Claim lines | Missing/blank procedure code | No missing/blank codes in seeded data | 06 |
| UAT-032 | Relationships | Claims without a matching member | No unmatched member rows | 06 |
| UAT-033 | Relationships | Claims without a matching provider | No unmatched provider rows | 06 |
| UAT-034 | Reconciliation | Claim header amount vs. sum of lines | Four seeded claims reconcile | 06 |
| UAT-035 | Enrollment | Review all enrollment records | Five records displayed | 07 |
| UAT-036 | Enrollment | Future effective-date validation | Future dates flagged for review | 07 |
| UAT-037 | Enrollment | Status/termination-date consistency | MEM1003 flagged by simplified rule | 07 |
| UAT-038 | Eligibility | Match claims to enrollment | Claim/enrollment relationships displayed | 07 |
| UAT-039 | Eligibility | Check service dates against coverage spans | Four claim rows returned; all PASS in captured run | 07 |
| UAT-040 | Combined report | Claims + members + providers + enrollment | Four claims combined into one result set | 08 |
| UAT-041 | Relationships | Validate member and provider references | Four claims PASS | 08 |
| UAT-042 | Reconciliation | Final header/line comparison | Four claims PASS | 08 |
| UAT-043 | Data quality | Combined structural exception check | Four claims PASS after status correction | 08 |
| UAT-044 | Reporting | Final claim status summary | Pending 2/$375; Denied 1/$95; Paid 1/$310; total $780 | 08 |

## Interpretation notes

- **PASS** means the observed output matched the expected test behavior. For negative tests, detecting the bad row is a passing test.
- **FAIL** is the validation result assigned to a data row, not necessarily a failed UAT test.
- **REVIEW** means a business rule or date condition needs human review.
- The enrollment lesson's date-window test allows a historical service date on/before `TermDate` even when the current enrollment status is `Terminated`. The earlier active-coverage tests additionally require `EnrollmentStatus = 'Active'`. These are two distinct checks, not interchangeable definitions of eligibility.
