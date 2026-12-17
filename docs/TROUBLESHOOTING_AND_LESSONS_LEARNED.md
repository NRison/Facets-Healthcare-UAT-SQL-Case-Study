# Troubleshooting and Lessons Learned

This file records issues encountered while building and testing the Facets-style SQL lab. All examples use synthetic data.

## 1. SSMS reopened in the `master` database

**Symptom:** `SELECT DB_NAME()` returned `master`, and a query against `dbo.Enrollment` returned `Invalid object name`.

**Cause:** A new SSMS query window/session was using the default database context. The lab database still existed.

**Correction:**

```sql
SELECT DB_NAME() AS CurrentDatabase;
USE Facets_UAT_Lab;
GO
```

Then confirm the table exists with `INFORMATION_SCHEMA.TABLES`. Reopening SSMS did not delete the database; the active query context was simply `master`.

![Database context error and correction](../evidence/screenshots/24-invalid-object-after-reopen.webp)

![Current database context](../evidence/screenshots/25-database-context-master.webp)

![Switching to the lab database](../evidence/screenshots/26-switch-to-lab-database.webp)

## 2. `TerminationDate` was not a physical column

**Symptom:** `Invalid column name 'TerminationDate'`.

**Cause:** The physical column in `dbo.Enrollment` is `TermDate`.

**Correction:** Inspect `INFORMATION_SCHEMA.COLUMNS`, then query `e.TermDate AS TerminationDate`. The alias changes the output heading; it does not rename the database column.

![Invalid column name](../evidence/screenshots/23-invalid-terminationdate-column.webp)

![Enrollment schema discovery](../evidence/screenshots/03-enrollment-schema-discovery.webp)

![Correct TermDate alias](../evidence/screenshots/04-termdate-alias-correction.webp)

## 3. `HeaderTotal` was not in `ClaimHeader`

**Symptom:** `Invalid column name 'HeaderTotal'` while reconciling claim totals.

**Cause:** `HeaderTotal` belongs to the simplified `EDI837_Staging` table. The actual `dbo.ClaimHeader` table uses `ClaimAmount`; `dbo.ClaimLine` uses `LineAmount`.

**Correction:** Inspect the schema and use the actual table columns.

![Invalid HeaderTotal reference](../evidence/screenshots/27-invalid-headertotal-column.webp)

![ClaimHeader schema](../evidence/screenshots/05-claimheader-schema-discovery.webp)

## 4. A deliberate amount mismatch was created and repaired

CLM7001 originally had two lines ($100 + $50) and a $150 header. Changing line 1 to $125 produced a $175 line total and a FAIL result. Restoring it to $100 returned the reconciliation to PASS. This is a positive example of negative testing followed by retesting.

![Intentional mismatch](../evidence/screenshots/08-reconciliation-defect-injected.webp)

![Successful retest](../evidence/screenshots/09-reconciliation-restored.webp)

## 5. Claim status correction

The seed row CLM7001 began as `Received`. The status exercise used `Paid`, `Pending`, and `Denied` as its accepted list, so `Received` was flagged. The row was updated to `Pending` and a follow-up SELECT verified the change. This is a lab-specific validation rule.

## 6. Active enrollment with a non-NULL TermDate

MEM1003 is marked Active but has a non-NULL TermDate. The simplified consistency test flags it. A future scheduled termination can be legitimate in a real payer system, so the correct UAT action is to document and clarify the business rule rather than automatically call it a production defect.

## Key lesson

Check database context and schema before debugging query logic. Use actual column names, distinguish validation results from UAT test outcomes, and preserve before/after evidence for negative testing and retesting.
