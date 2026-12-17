# UAT Test Execution Log

## Environment
- Database: `Facets_UAT_Lab`
- Platform: Microsoft SQL Server (local learning instance)
- Client: SQL Server Management Studio (SSMS)
- Dataset: Fictional / synthetic
- Execution date represented by captured evidence: 2026-12-17
- Tester: Self-directed portfolio exercise

## Execution summary

| Test range | Area | Recorded outcome | Evidence / notes |
|---|---|---|---|
| UAT-001–006 | Member and eligibility | Completed | Five member/enrollment records; date-based eligibility exercises |
| UAT-007–012 | EDI 834 staging | Completed | Five staged records; missing ID, invalid plan/group, date-range, duplicate checks |
| UAT-013–019 | EDI 837 staging | Completed | Five staged records; member, provider NPI, duplicate control number, totals, coverage checks |
| UAT-020–023 | Reporting and reconciliation | Completed | Enrollment/claim reports, provider volume, header-to-line reconciliation |
| UAT-024–034 | Claim status and claim-line data quality | PASS | Invalid `Received` status identified; CLM7001 corrected to `Pending`; duplicate/line/member/provider checks and reconciliation completed |
| UAT-035–039 | Enrollment and eligibility | PASS | Future dates flagged; MEM1003 status/date exception identified; claim date-window checks completed |
| UAT-040–044 | Combined UAT reporting | PASS | Four claims combined; relationships and amounts passed; final status summary produced |

## Final captured metrics

| Metric | Result |
|---|---:|
| Claims in final dataset | 4 |
| Total claim amount | $780.00 |
| Pending claims | 2 ($375.00) |
| Denied claims | 1 ($95.00) |
| Paid claims | 1 ($310.00) |
| Member/provider relationship checks | 4 of 4 PASS |
| Claim header/line reconciliations | 4 of 4 PASS |
| Combined data-quality checks | 4 of 4 PASS |

## Important execution-state note

The setup script initially seeds CLM7001 with `ClaimStatus = 'Received'`. During the status-validation exercise, the lab's accepted list was `Paid`, `Pending`, and `Denied`; `Received` was flagged and the synthetic row was updated to `Pending`. The final Lesson 13 screenshots reflect that corrected state. Re-running the setup script resets the database to its original seed values, including `Received`.

## Retest / troubleshooting record

| Issue | Root cause | Correction / lesson |
|---|---|---|
| `Invalid object name 'dbo.Enrollment'` after reopening | SSMS session was in `master`, not `Facets_UAT_Lab` | Check `SELECT DB_NAME()` and execute `USE Facets_UAT_Lab; GO` |
| `Invalid column name 'TerminationDate'` | The actual `Enrollment` column is `TermDate` | Query `TermDate`; use `TermDate AS TerminationDate` only as a display alias |
| `Invalid column name 'HeaderTotal'` | The actual `ClaimHeader` field is `ClaimAmount` | Inspect `INFORMATION_SCHEMA.COLUMNS`; use the real column name |
| Active enrollment with non-NULL TermDate | Simplified rule flagged MEM1003 | Record as an exception requiring business review; scheduled future terminations may be valid |

The screenshots document the main schema-discovery, correction, retest, and final-report stages. No real patient data is used.
