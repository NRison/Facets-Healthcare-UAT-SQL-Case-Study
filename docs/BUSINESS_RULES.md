# Business Rules and Validation Assumptions

These are simplified learning-lab rules, not universal payer rules. In a real UAT engagement, confirm each rule against approved requirements, plan documents, payer configuration, and companion guides.

## Member and enrollment
1. `MemberID` is unique.
2. Enrollment references an existing member and plan.
3. Effective date is required.
4. `TermDate` cannot precede `EffectiveDate`.
5. The active-coverage checks in scripts 02 and 04 require `EnrollmentStatus = 'Active'`, `EffectiveDate <= ServiceDate`, and `TermDate IS NULL OR TermDate >= ServiceDate`.
6. Lesson 12 also demonstrates a historical date-window check: a service date within the recorded effective/termination span can pass even if the current status is `Terminated`; Pending is explicitly marked REVIEW. This demonstrates why UAT must define whether it is testing current status or historical coverage on a service date.
7. The Lesson 12 simplified status/date consistency rule flags Active rows with any non-NULL TermDate. MEM1003 is an intentional review case; future-dated terminations may be legitimate in real systems.

## Provider and claims
1. ProviderID and NPI are unique in this lab.
2. Provider network status is In Network, Out of Network, or Inactive.
3. Claim control number is unique in the claim header.
4. Claim amount cannot be negative.
5. Seeded claim header amounts equal the sum of claim-line amounts.
6. A claim's member should have active coverage on its service date under the strict active-coverage test.
7. The claim status validation lesson uses `Paid`, `Pending`, and `Denied` as its allowed final list; the seed's `Received` status is deliberately flagged and then corrected for the final report.

## Simplified 834 / 837

See scripts 03 and 04. These staging tables contain selected fields only. They are not raw X12 parsers and do not implement complete transaction validation.

## Scope limitations

No raw X12 segment parsing, envelope/loop validation, companion-guide implementation, full NPI check-digit validation, COB, authorization, accumulators, pricing, coding edits, timely filing, or complete adjudication logic.
