-- V8LS foreign-key indexes identified by the initial performance advisor.
create index user_roles_granted_by_idx
  on private.user_roles (granted_by)
  where granted_by is not null;

create index creator_applications_reviewed_by_idx
  on public.creator_applications (reviewed_by)
  where reviewed_by is not null;

create index reading_progress_chapter_id_idx
  on public.reading_progress (chapter_id);

create index user_library_manga_id_idx
  on public.user_library (manga_id);
