# Screenshot Redaction Report

## Actions taken

- Two selected SSMS screenshots contained a local Windows account label in the query-window title bar. Those title bars were covered with an opaque redaction band and replaced with the neutral label **WINDOW TITLE REDACTED**.
- The included evidence was reviewed for visible Windows usernames, computer/device names, SIDs, local filesystem paths, credentials, connection strings, and real patient/member data. No SID, credential, or real patient data is intentionally included in this evidence set.
- Only the annotated, redacted copies in this folder are included. Original unredacted source screenshots are not copied into the repository.
- The project uses fictional member IDs, claim IDs, provider names, and synthetic amounts.

## Important limitation

Image redaction is not a guarantee. Before making a public repository, review every screenshot at full resolution and inspect the rendered GitHub README. If any identifier is revealed by cropping, OCR, metadata, or a later screenshot, remove or re-redact it. Do not add raw SQL Server logs, registry exports, database backups, or files containing personal identifiers.
