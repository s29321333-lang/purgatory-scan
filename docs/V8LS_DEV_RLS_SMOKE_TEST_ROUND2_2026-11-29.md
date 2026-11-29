# V8LS DEV RLS Smoke Test — Round 2 (2026-11-29)

## Environment
- Project: `Purgatory-scan-dev` (`nulzkiyleggrdjhgynnb`)
- Production untouched.
- Test identities: Creator 1, Creator 2, Admin, Reader 1, Reader 2.
- All tests executed in isolated SQL transactions using `SET LOCAL ROLE authenticated` and the selected test identity's JWT subject claim.

## Chapter and page ownership
| Test | Expected | Observed |
|---|---|---|
| Creator 1 reads own private chapter and page | 1 / 1 | PASS — 1 / 1 |
| Creator 2 reads Creator 1 private chapter/page | 0 / 0 | PASS — 0 / 0 |
| Reader reads private chapter/page | 0 / 0 | PASS — 0 / 0 |
| Admin reads private chapter/page | 1 / 1 | PASS — 1 / 1 |
| Creator 2 inserts chapter under Creator 1 manga | Rejected | PASS — RLS SQLSTATE 42501 |

## Published content
- Reader 1 could read the published manga, chapter and page fixture: PASS (1 row each).

## User data isolation
| Test | Expected | Observed |
|---|---|---|
| Reader 1 reads own library entry | 1 | PASS |
| Reader 1 reads own reading progress | 1 | PASS |
| Reader 1 reads own creator application | 1 | PASS |
| Reader 2 reads Reader 1 library/progress/application | 0 / 0 / 0 | PASS |
| Admin reads Reader 1 creator application | 1 | PASS |
| Reader 2 inserts library row claiming Reader 1 as owner | Rejected | PASS — RLS SQLSTATE 42501 |
| Reader 2 inserts progress row claiming Reader 1 as owner | Rejected | PASS — RLS SQLSTATE 42501 |

## Cleanup
Temporary manga, chapters, pages, library/progress rows and creator application were removed. Verification query returned zero remaining test rows.

## Important limits
- SQL-level RLS checks are not equivalent to real PostgREST/Data API calls using signed-in browser sessions.
- Storage buckets and Storage object policies are not configured/tested for V8LS yet.
- Role assignment is currently a controlled dev-only SQL operation; production role-management RPC is not implemented.
- Do not merge the V8LS pull request or change production without separate explicit approval.
