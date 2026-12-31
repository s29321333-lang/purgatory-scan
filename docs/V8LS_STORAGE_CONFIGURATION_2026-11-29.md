# V8LS Storage configuration — 2026-11-29

## Applied in development

Target project: `Purgatory-scan-dev` (`nulzkiyleggrdjhgynnb`). Production was not touched.

Two buckets were created:

| Bucket | Visibility | Max file size | MIME types |
|---|---|---:|---|
| `manga-drafts` | Private | 15 MiB | JPEG, PNG, WebP, GIF |
| `manga-published` | Public | 15 MiB | JPEG, PNG, WebP, GIF |

## Object policies

Eight policies were installed on `storage.objects`.

- Drafts: authenticated creators can select, upload, update, and delete files only when the path follows `<creator_uuid>/<manga_uuid>/<filename>`, the first folder matches `auth.uid()`, and the manga row belongs to that user. Admins can manage draft objects.
- Published: only admins can list/select, upload, update, or delete object metadata. Public bucket semantics allow public downloads by URL; public listing is not granted by these policies.

The `manga-published` bucket is intentionally not writable by creators directly. A future approved publishing operation must copy/promote files through trusted server-side logic or an admin-controlled process.

## Verification

Post-application read-back confirmed:
- Both buckets exist with expected visibility, size limit, and MIME allowlist.
- All eight named policies exist with the intended commands and authenticated role scope.
- Storage object RLS remains enabled.
- No file objects or manga page records were created during configuration.

Supabase Security Advisor currently reports:
- Informational: `private.user_roles` has RLS enabled and no direct policies (intentional; clients have no direct access).
- Warning: Auth leaked-password protection is disabled; this is a project Auth setting and remains to be enabled/reviewed.
Performance Advisor reports two unused indexes in this empty test project; expected before real query traffic.

## Remaining validation

The SQL metadata read-back is not a substitute for real Storage API tests with signed-in JWT sessions. Next verify creator A upload/read/delete, creator B denial, reader denial, admin access, public download behavior, file type/size rejection, and published-bucket write denial for creators. Also validate path generation in the frontend before integrating this into V7/V8LS UI.

No production project, V7 frontend, `main` branch, or pull request merge was changed.
