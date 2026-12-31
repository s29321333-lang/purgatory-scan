-- Remove broad default grants and re-apply the V8LS least-privilege matrix.
revoke all privileges on table
  public.profiles,
  public.mangas,
  public.chapters,
  public.chapter_pages,
  public.user_library,
  public.reading_progress,
  public.creator_applications
from public, anon, authenticated, service_role;

grant select on table
  public.profiles,
  public.mangas,
  public.chapters,
  public.chapter_pages
to anon;

grant select, insert, update on table public.profiles to authenticated;
grant select, insert, update, delete on table
  public.mangas,
  public.chapters,
  public.chapter_pages
to authenticated;
grant select, insert, delete on table public.user_library to authenticated;
grant select, insert, update, delete on table public.reading_progress to authenticated;
grant select, insert on table public.creator_applications to authenticated;

-- Server-only role retains full table access; never expose its key in a client.
grant all privileges on table
  public.profiles,
  public.mangas,
  public.chapters,
  public.chapter_pages,
  public.user_library,
  public.reading_progress,
  public.creator_applications
to service_role;
