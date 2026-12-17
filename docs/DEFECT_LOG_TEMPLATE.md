# Defect Log Template

Use this when observed behavior differs from an approved expected result. The deliberately invalid seed records are negative test data, not automatically product defects.

- Defect ID:
- Related test ID:
- Title:
- Environment:
- Date found:
- Severity: Critical / High / Medium / Low
- Priority: High / Medium / Low
- Status: New / In Progress / Fixed / Ready for Retest / Closed / Deferred

## Description
What happened and why does it differ from expected behavior?

## Preconditions
Required member, enrollment, provider, claim, or staging data.

## Steps to reproduce
1.
2.
3.

## Expected result

## Actual result

## Evidence
Sanitized screenshot or query output under `evidence/`.

## Retest
- Retest date:
- Retest result:
- Final status:
- Notes:

## Example training observation (not a product defect)
UAT-017 identifies staged claim 837-005 with header total $200.00 and line total $150.00. Expected behavior is to flag the mismatch. If the query returns `REJECT - CLAIM TOTAL MISMATCH`, the validation worked as designed; the test passed.
