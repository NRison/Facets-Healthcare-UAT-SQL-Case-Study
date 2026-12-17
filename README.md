<div align="center">

# 🟨 Facets-Style Healthcare UAT SQL Case Study

**SQL Server · Healthcare Enrollment · Eligibility · Claims · EDI 834 / 837 · UAT**

![SQL Server](https://img.shields.io/badge/SQL_Server-T--SQL-CC2927?logo=microsoftsqlserver&logoColor=white)
![Project](https://img.shields.io/badge/Project-Synthetic_UAT_Lab-1F6FEB)
![Evidence](https://img.shields.io/badge/Evidence-Annotated_Screenshots-F1C40F?logoColor=111111)
![Privacy](https://img.shields.io/badge/Privacy-Redacted_Examples-238636)

*A hands-on portfolio case study demonstrating how SQL can be used to inspect healthcare-style data, validate business rules, detect exceptions, reconcile claim amounts, and produce a final UAT summary.*

</div>

> 🟨 **Project boundary:** This is a self-directed simulation built in SQL Server using fictional data. It is **not** an actual Facets installation, a copy of proprietary Facets tables, or a production healthcare claims platform. The 834/837 tables contain selected staging fields; they are not full X12 parsers.

## 🔎 Project at a glance

| Item | Details |
|---|---|
| Database | `Facets_UAT_Lab` |
| Platform | Microsoft SQL Server + SSMS |
| Level | Beginner to early-intermediate SQL / UAT practice |
| Data | Entirely synthetic |
| Main entities | Member, Enrollment, PlanReference, Provider, ClaimHeader, ClaimLine |
| Staging | EDI834_Staging, EDI837_Staging |
| Test coverage | 44 documented UAT scenarios across setup, member/enrollment, EDI, claims, and reporting |
| Final captured run | 4 claims; $780.00 total; all final combined checks PASS |

## 🎯 Why this project exists

The goal was to move beyond isolated SQL exercises and build a small, repeatable UAT workflow similar to tasks a junior healthcare systems analyst, QA analyst, or data analyst might perform: inspect records, compare them with simple business rules, identify exceptions, correct synthetic test data, retest, and summarize the outcome.

### Skills demonstrated

- SQL Server database and table setup
- `SELECT`, `WHERE`, `ORDER BY`, `DISTINCT`, `CASE`
- Aggregate functions: `COUNT`, `SUM`, `AVG`, `MIN`, `MAX`
- `GROUP BY` and `HAVING`
- `INNER JOIN` and `LEFT JOIN`
- `INFORMATION_SCHEMA` for schema discovery
- Date-window and eligibility checks
- Data-quality exception detection
- Claim header-to-line financial reconciliation
- Positive and negative testing, correction, and retesting
- UAT test-case and evidence documentation

## 🗂️ Repository map

```text
Facets-Healthcare-UAT-SQL-Case-Study/
├── README.md
├── sql/
│   ├── 01_create_database_schema_and_seed.sql
│   ├── 02_member_eligibility_tests.sql
│   ├── 03_edi834_enrollment_tests.sql
│   ├── 04_edi837_claim_tests.sql
│   ├── 05_reporting_and_uat_summary.sql
│   ├── 06_claim_status_and_data_quality.sql
│   ├── 07_enrollment_eligibility_lesson12.sql
│   ├── 08_combined_uat_lesson13.sql
│   └── 09_schema_discovery_reference.sql
├── docs/
│   ├── BUSINESS_RULES.md
│   ├── UAT_TEST_CASES.md
│   ├── TEST_EXECUTION_LOG.md
│   ├── TROUBLESHOOTING_AND_LESSONS_LEARNED.md
│   ├── FINAL_UAT_SUMMARY.md
│   ├── DEFECT_LOG_TEMPLATE.md
│   └── GLOSSARY.md
└── evidence/
    ├── README.md
    ├── REDACTION-REPORT.md
    └── screenshots/  (annotated evidence)
```

## 🚀 Run the lab

1. Open SQL Server Management Studio and connect to your local SQL Server instance.
2. Open and execute `sql/01_create_database_schema_and_seed.sql`.
3. Execute scripts `02` through `05` for member/enrollment, EDI, and reporting exercises.
4. Execute `06_claim_status_and_data_quality.sql`, then `07_enrollment_eligibility_lesson12.sql`, then `08_combined_uat_lesson13.sql`.
5. Use `09_schema_discovery_reference.sql` as a reference when checking database context and actual table columns.
6. Compare outputs with `docs/UAT_TEST_CASES.md` and the recorded results in `docs/TEST_EXECUTION_LOG.md`.

> ⚠️ **Destructive setup warning:** Script 01 drops and recreates `Facets_UAT_Lab` if it already exists. It deletes the current lab database and its test changes. Run it only in a disposable local practice environment. Re-running it resets CLM7001 to its original seeded `Received` status.

## 🧩 Data model

```mermaid
erDiagram
    Member ||--o{ Enrollment : has
    PlanReference ||--o{ Enrollment : defines
    Member ||--o{ ClaimHeader : submits
    Provider ||--o{ ClaimHeader : services
    ClaimHeader ||--|{ ClaimLine : contains
```

The diagram is a simplified learning model. The staging tables intentionally do not enforce every production relationship.

## 🖼️ Evidence walkthrough — read the screenshots like a tester

The screenshots are embedded here so a reviewer can see the work without downloading the whole repository. Yellow labels and arrows were added to direct attention to the exact result or code area being discussed.

### 1. Database setup and schema discovery

The lab creates eight tables. The staging insert screenshot confirms that five synthetic 837 rows were inserted. The inventory screenshot shows the tables available to query.

![EDI 837 staging seed inserted](evidence/screenshots/01-edi837-staging-seed-loaded.webp)

![Eight lab tables in SQL Server](evidence/screenshots/02-database-table-inventory.webp)

### 2. Discover the schema before guessing column names

One useful troubleshooting lesson was that the display-friendly label `TerminationDate` was not a physical column. The real `Enrollment` column is `TermDate`. `INFORMATION_SCHEMA.COLUMNS` exposed the real schema, and `TermDate AS TerminationDate` produced the desired result heading without changing the table.

![Enrollment schema discovery](evidence/screenshots/03-enrollment-schema-discovery.webp)

![Correct TermDate alias](evidence/screenshots/04-termdate-alias-correction.webp)

The same principle applied to claim reconciliation: `ClaimHeader` uses `ClaimAmount`, while `ClaimLine` uses `LineAmount`. `HeaderTotal` exists in the simplified EDI 837 staging table, not in `ClaimHeader`.

![ClaimHeader schema discovery](evidence/screenshots/05-claimheader-schema-discovery.webp)

![ClaimLine schema discovery](evidence/screenshots/06-claimline-schema-discovery.webp)

The screenshots below show two additional debugging steps: checking the active database after reopening SSMS, and correcting the query context before retrying the table lookup. The `HeaderTotal` error was resolved by inspecting the actual `ClaimHeader` schema.

![Invalid object name after reopening SSMS](evidence/screenshots/24-invalid-object-after-reopen.webp)

![Database context was master](evidence/screenshots/25-database-context-master.webp)

![Switched to Facets_UAT_Lab](evidence/screenshots/26-switch-to-lab-database.webp)

![Incorrect HeaderTotal column](evidence/screenshots/27-invalid-headertotal-column.webp)

### 3. Claim reconciliation — create a defect, detect it, retest

CLM7001 began with two lines ($100 + $50) and a $150 header. The test deliberately changed line 1 to $125, producing a $175 line total. The reconciliation query correctly returned a mismatch. Restoring the line to $100 returned the claim to PASS. This sequence demonstrates negative testing and retesting rather than merely showing a successful query.

![Initial claim reconciliation](evidence/screenshots/07-claim-reconciliation-baseline.webp)

![Intentional $25 mismatch](evidence/screenshots/08-reconciliation-defect-injected.webp)

![Successful reconciliation retest](evidence/screenshots/09-reconciliation-restored.webp)

### 4. Claim status validation and correction

The seed data originally contained `Received` for CLM7001. In the status-validation exercise, the accepted list was `Paid`, `Pending`, and `Denied`, so `Received` was flagged. The synthetic row was updated to `Pending`, and a follow-up SELECT verified the change. This is a lab-specific rule and not a claim that every payer must use the same statuses.

![Claim status validation](evidence/screenshots/10-claim-status-validation.webp)

![Controlled claim status correction](evidence/screenshots/11-claim-status-correction.webp)

![Claim status retest](evidence/screenshots/12-claim-status-retest.webp)

### 5. Enrollment and eligibility validation

Five enrollment records were reviewed. Future effective dates were flagged for review relative to the run date captured in the screenshots (December 17, 2026). MEM1003 was also flagged by a simplified rule because its status was Active while `TermDate` was populated. This is a business-rule exception to investigate; a scheduled future termination may be valid in a real system.

![Enrollment baseline](evidence/screenshots/13-enrollment-baseline.webp)

![Future effective-date validation](evidence/screenshots/14-effective-date-validation.webp)

![Enrollment status and termination-date exception](evidence/screenshots/15-enrollment-date-exception.webp)

The claim-to-enrollment LEFT JOIN then connected each claim to its member's enrollment record. The final date-window check considered the service date relative to the effective and termination dates. CLM7004 passed this historical date-window check because its June 15, 2025 service date fell before the December 31, 2025 term date—even though its enrollment status was Terminated. Earlier active-coverage tests additionally required `EnrollmentStatus = 'Active'`; these are distinct checks.

![Claim to enrollment LEFT JOIN](evidence/screenshots/16-claim-to-enrollment-join.webp)

![Service-date eligibility results](evidence/screenshots/17-service-date-eligibility-check.webp)

### 6. Combined UAT reporting

The final lesson combined claims, member names, provider names, service dates, amounts, claim statuses, and enrollment statuses. The follow-up tests validated relationships, reconciled amounts, and checked selected structural data-quality rules.

![Combined claims overview](evidence/screenshots/18-combined-claims-overview.webp)

![Member and provider relationship validation](evidence/screenshots/19-member-provider-relationship-check.webp)

![Final claim amount reconciliation](evidence/screenshots/20-financial-reconciliation-final.webp)

![Combined data-quality validation](evidence/screenshots/21-combined-data-quality-check.webp)

![Final claim status summary](evidence/screenshots/22-final-claim-status-report.webp)

## 📊 Final captured results

### Claim status and financial summary

| Claim status | Count | Total amount | Average | Minimum | Maximum |
|---|---:|---:|---:|---:|---:|
| Pending | 2 | $375.00 | $187.50 | $150.00 | $225.00 |
| Denied | 1 | $95.00 | $95.00 | $95.00 | $95.00 |
| Paid | 1 | $310.00 | $310.00 | $310.00 | $310.00 |
| **Total** | **4** | **$780.00** | **$195.00** | **$95.00** | **$310.00** |

### Final Lesson 13 checks

| Check | Observed result |
|---|---|
| Combined claims overview | 4 rows returned |
| Member/provider relationships | 4 of 4 PASS |
| Header/line reconciliation | 4 of 4 PASS |
| Combined structural data quality | 4 of 4 PASS |
| Final claim amount | $780.00 |

## 🧰 Troubleshooting and what I learned

| Issue encountered | Why it happened | What fixed it / what I learned |
|---|---|---|
| `Invalid object name 'dbo.Enrollment'` after reopening SSMS | Query window was using `master` | Check `SELECT DB_NAME()` and run `USE Facets_UAT_Lab; GO` |
| `Invalid column name 'TerminationDate'` | Physical column is `TermDate` | Inspect `INFORMATION_SCHEMA.COLUMNS`; use `TermDate AS TerminationDate` for a display alias |
| `Invalid column name 'HeaderTotal'` | `ClaimHeader` stores `ClaimAmount`; `HeaderTotal` belongs to EDI staging | Query the correct table schema before writing joins |
| Active enrollment with a non-NULL TermDate | Simplified consistency rule detected an exception | Document it for business review; do not assume it is automatically a production defect |

The error screenshots and corrections are also documented in [`docs/TROUBLESHOOTING_AND_LESSONS_LEARNED.md`](docs/TROUBLESHOOTING_AND_LESSONS_LEARNED.md).

## 📚 Documentation index

- [`docs/UAT_TEST_CASES.md`](docs/UAT_TEST_CASES.md) — scenario inventory and expected results
- [`docs/TEST_EXECUTION_LOG.md`](docs/TEST_EXECUTION_LOG.md) — execution summary, actual outcomes, and retest notes
- [`docs/BUSINESS_RULES.md`](docs/BUSINESS_RULES.md) — simplified assumptions used in the lab
- [`docs/TROUBLESHOOTING_AND_LESSONS_LEARNED.md`](docs/TROUBLESHOOTING_AND_LESSONS_LEARNED.md) — errors, root causes, and corrections
- [`docs/FINAL_UAT_SUMMARY.md`](docs/FINAL_UAT_SUMMARY.md) — final results and conclusion
- [`docs/DEFECT_LOG_TEMPLATE.md`](docs/DEFECT_LOG_TEMPLATE.md) — reusable defect template
- [`docs/GLOSSARY.md`](docs/GLOSSARY.md) — healthcare and UAT terminology
- [`evidence/REDACTION-REPORT.md`](evidence/REDACTION-REPORT.md) — screenshot privacy review

## 🔐 Privacy and responsible publication

- No real patient/member information is used.
- Two local query-window title bars that exposed a Windows account label were redacted in the included screenshot copies.
- No SIDs, credentials, connection strings, raw SQL Server logs, registry exports, or local database backups are included.
- Recheck every image at full resolution before publishing. Do not upload unredacted originals.

## 🧭 Limitations and next steps

This lab does not implement raw X12 834/837 parsing, payer-specific companion guides, complete eligibility/adjudication, pricing, coding edits, COB, authorization, accumulators, or production security controls. The synthetic dataset is deliberately small and the business rules are simplified.

Possible future enhancements include adding more edge cases, building a repeatable SQL test harness, creating a defect dashboard, and documenting test evidence in a formal test execution report.

## 📝 Portfolio summary

Built a SQL Server healthcare-style UAT lab using synthetic member, enrollment, provider, claim, and EDI staging data. Wrote SQL tests for enrollment and eligibility, 834/837 staging validation, claim status and data quality, multi-table relationships, financial reconciliation, and final reporting. Investigated schema and database-context errors, corrected synthetic test data, and documented retesting with annotated, redacted screenshots.
