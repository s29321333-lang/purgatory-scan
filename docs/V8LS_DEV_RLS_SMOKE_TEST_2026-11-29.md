# V8LS DEV RLS Smoke Test — 2026-11-29

## Environment
- Project: `Purgatory-scan-dev`
- Project ref: `nulzkiyleggrdjhgynnb`
- Production project was not touched.
- Test users: admin, creator1, creator2, reader1, reader2.
- All five users had a generated profile and initial `reader` role before role assignment.

## Role assignment verified
| Test account | Assigned role |
|---|---|
| admin.test@forge.local | `admin` |
| creator1.test@forge.local | `creator` |
| creator2.test@forge.local | `creator` |
| reader1.test@forge.local | `reader` |
| reader2.test@forge.local | `reader` |

## SQL-level RLS smoke tests
Executed using `SET LOCAL ROLE authenticated` and the corresponding test user's JWT subject claim in isolated transactions.

| Test | Expected | Observed |
|---|---|---|
| Creator 1 reads own draft manga | 1 row | PASS — 1 row |
| Creator 2 reads Creator 1's draft | 0 rows | PASS — 0 rows |
| Reader reads Creator 1's draft | 0 rows | PASS — 0 rows |
| Admin reads Creator 1's draft | 1 row | PASS — 1 row |
| Creator 2 updates Creator 1's draft | 0 affected rows | PASS — no row returned |
| Creator 1 updates own draft | 1 affected row | PASS — row returned |
| Admin updates Creator 1's draft | 1 affected row | PASS — row returned |
| Reader inserts a manga | Rejected by RLS | PASS — PostgreSQL returned SQLSTATE 42501 |

## Cleanup
The temporary test manga was deleted using the admin test identity. Follow-up query confirmed zero rows matching the test slug prefix remained.

## Limits / next tests
- These are SQL-level RLS smoke tests, not end-to-end Data API tests using five real client login sessions.
- Storage bucket policies have not been created/tested for V8LS.
- Still to test: chapter/page ownership, user-library isolation, reading-progress isolation, creator-application visibility, and end-to-end JWT/Data API requests.
- Do not merge the V8LS pull request or modify production without separate explicit approval.
