-- Project Forge / Purgatory Scan V8LS
-- Initial core schema for the isolated Purgatory-scan-dev project only.
-- Roles are provisioned only by trusted database administration; no client role writes.

begin;

create schema if not exists private;
revoke all on schema private from public, anon, authenticated;
grant usage on schema private to anon, authenticated;

create table public.profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  username text not null unique,
  display_name text,
  bio text,
  avatar_path text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint profiles_username_length check (char_length(username) between 3 and 32)
);

create table private.user_roles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  role text not null check (role in ('reader', 'creator', 'admin')),
  granted_by uuid references auth.users(id),
  granted_at timestamptz not null default now()
);

alter table private.user_roles enable row level security;
revoke all on table private.user_roles from public, anon, authenticated;

create function private.has_role(p_role text)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from private.user_roles ur
    where ur.user_id = (select auth.uid())
      and ur.role = p_role
  );
$$;

revoke all on function private.has_role(text) from public;
grant execute on function private.has_role(text) to anon, authenticated;

create function private.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (user_id, username)
  values (new.id, 'reader_' || left(replace(new.id::text, '-', ''), 24));
  insert into private.user_roles (user_id, role) values (new.id, 'reader');
  return new;
end;
$$;

revoke all on function private.handle_new_user() from public, anon, authenticated;

create trigger v8ls_create_profile_after_signup
after insert on auth.users
for each row execute function private.handle_new_user();

create table public.mangas (
  id uuid primary key default gen_random_uuid(),
  creator_id uuid not null references auth.users(id),
  slug text unique,
  title text not null,
  description text,
  cover_path text,
  status text not null default 'draft'
    check (status in ('draft', 'published', 'paused', 'archived')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  published_at timestamptz
);

create table public.chapters (
  id uuid primary key default gen_random_uuid(),
  manga_id uuid not null references public.mangas(id) on delete cascade,
  chapter_number numeric(8,2) not null,
  title text,
  status text not null default 'draft'
    check (status in ('draft', 'published')),
  published_at timestamptz,
  created_at timestamptz not null default now(),
  constraint chapters_manga_number_unique unique (manga_id, chapter_number)
);

create table public.chapter_pages (
  id uuid primary key default gen_random_uuid(),
  chapter_id uuid not null references public.chapters(id) on delete cascade,
  page_number integer not null check (page_number > 0),
  storage_path text not null,
  created_at timestamptz not null default now(),
  constraint chapter_pages_number_unique unique (chapter_id, page_number)
);

create table public.user_library (
  user_id uuid not null references auth.users(id) on delete cascade,
  manga_id uuid not null references public.mangas(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, manga_id)
);

create table public.reading_progress (
  user_id uuid not null references auth.users(id) on delete cascade,
  chapter_id uuid not null references public.chapters(id) on delete cascade,
  last_page integer not null default 1 check (last_page > 0),
  updated_at timestamptz not null default now(),
  primary key (user_id, chapter_id)
);

create table public.creator_applications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  message text not null,
  status text not null default 'pending'
    check (status in ('pending', 'approved', 'rejected')),
  reviewed_by uuid references auth.users(id),
  reviewed_at timestamptz,
  created_at timestamptz not null default now(),
  constraint creator_applications_message_length check (char_length(message) between 10 and 3000)
);

create index mangas_creator_status_idx on public.mangas (creator_id, status);
create index chapters_manga_status_idx on public.chapters (manga_id, status);
create index chapter_pages_chapter_page_idx on public.chapter_pages (chapter_id, page_number);
create index reading_progress_user_updated_idx on public.reading_progress (user_id, updated_at desc);
create index creator_applications_user_status_idx on public.creator_applications (user_id, status);

alter table public.profiles enable row level security;
alter table public.mangas enable row level security;
alter table public.chapters enable row level security;
alter table public.chapter_pages enable row level security;
alter table public.user_library enable row level security;
alter table public.reading_progress enable row level security;
alter table public.creator_applications enable row level security;

create policy profiles_public_read
on public.profiles for select
to anon, authenticated
using (true);

create policy profiles_insert_own
on public.profiles for insert
to authenticated
with check ((select auth.uid()) = user_id);

create policy profiles_update_own
on public.profiles for update
to authenticated
using ((select auth.uid()) = user_id)
with check ((select auth.uid()) = user_id);

create policy mangas_read_published_or_owned
on public.mangas for select
to anon, authenticated
using (
  status = 'published'
  or (
    creator_id = (select auth.uid())
    and private.has_role('creator')
  )
  or private.has_role('admin')
);

create policy mangas_create_as_creator
on public.mangas for insert
to authenticated
with check (
  creator_id = (select auth.uid())
  and private.has_role('creator')
);

create policy mangas_update_as_owner_or_admin
on public.mangas for update
to authenticated
using (
  (creator_id = (select auth.uid()) and private.has_role('creator'))
  or private.has_role('admin')
)
with check (
  (creator_id = (select auth.uid()) and private.has_role('creator'))
  or private.has_role('admin')
);

create policy mangas_delete_as_owner_or_admin
on public.mangas for delete
to authenticated
using (
  (creator_id = (select auth.uid()) and private.has_role('creator'))
  or private.has_role('admin')
);

create policy chapters_read_published_or_owned
on public.chapters for select
to anon, authenticated
using (
  exists (
    select 1
    from public.mangas m
    where m.id = chapters.manga_id
      and (
        (m.status = 'published' and chapters.status = 'published')
        or (m.creator_id = (select auth.uid()) and private.has_role('creator'))
        or private.has_role('admin')
      )
  )
);

create policy chapters_create_for_owned_manga
on public.chapters for insert
to authenticated
with check (
  private.has_role('creator')
  and exists (
    select 1 from public.mangas m
    where m.id = chapters.manga_id
      and m.creator_id = (select auth.uid())
  )
);

create policy chapters_update_for_owned_manga
on public.chapters for update
to authenticated
using (
  private.has_role('admin')
  or (
    private.has_role('creator')
    and exists (
      select 1 from public.mangas m
      where m.id = chapters.manga_id
        and m.creator_id = (select auth.uid())
    )
  )
)
with check (
  private.has_role('admin')
  or (
    private.has_role('creator')
    and exists (
      select 1 from public.mangas m
      where m.id = chapters.manga_id
        and m.creator_id = (select auth.uid())
    )
  )
);

create policy chapters_delete_for_owned_manga
on public.chapters for delete
to authenticated
using (
  private.has_role('admin')
  or (
    private.has_role('creator')
    and exists (
      select 1 from public.mangas m
      where m.id = chapters.manga_id
        and m.creator_id = (select auth.uid())
    )
  )
);

create policy pages_read_published_or_owned
on public.chapter_pages for select
to anon, authenticated
using (
  exists (
    select 1
    from public.chapters c
    join public.mangas m on m.id = c.manga_id
    where c.id = chapter_pages.chapter_id
      and (
        (m.status = 'published' and c.status = 'published')
        or (m.creator_id = (select auth.uid()) and private.has_role('creator'))
        or private.has_role('admin')
      )
  )
);

create policy pages_create_for_owned_manga
on public.chapter_pages for insert
to authenticated
with check (
  private.has_role('creator')
  and exists (
    select 1
    from public.chapters c
    join public.mangas m on m.id = c.manga_id
    where c.id = chapter_pages.chapter_id
      and m.creator_id = (select auth.uid())
  )
);

create policy pages_update_for_owned_manga
on public.chapter_pages for update
to authenticated
using (
  private.has_role('admin')
  or (
    private.has_role('creator')
    and exists (
      select 1
      from public.chapters c
      join public.mangas m on m.id = c.manga_id
      where c.id = chapter_pages.chapter_id
        and m.creator_id = (select auth.uid())
    )
  )
)
with check (
  private.has_role('admin')
  or (
    private.has_role('creator')
    and exists (
      select 1
      from public.chapters c
      join public.mangas m on m.id = c.manga_id
      where c.id = chapter_pages.chapter_id
        and m.creator_id = (select auth.uid())
    )
  )
);

create policy pages_delete_for_owned_manga
on public.chapter_pages for delete
to authenticated
using (
  private.has_role('admin')
  or (
    private.has_role('creator')
    and exists (
      select 1
      from public.chapters c
      join public.mangas m on m.id = c.manga_id
      where c.id = chapter_pages.chapter_id
        and m.creator_id = (select auth.uid())
    )
  )
);

create policy library_read_own
on public.user_library for select
to authenticated
using ((select auth.uid()) = user_id);

create policy library_insert_own_published
on public.user_library for insert
to authenticated
with check (
  (select auth.uid()) = user_id
  and exists (
    select 1 from public.mangas m
    where m.id = user_library.manga_id
      and m.status = 'published'
  )
);

create policy library_delete_own
on public.user_library for delete
to authenticated
using ((select auth.uid()) = user_id);

create policy progress_read_own
on public.reading_progress for select
to authenticated
using ((select auth.uid()) = user_id);

create policy progress_insert_own_published
on public.reading_progress for insert
to authenticated
with check (
  (select auth.uid()) = user_id
  and exists (
    select 1
    from public.chapters c
    join public.mangas m on m.id = c.manga_id
    where c.id = reading_progress.chapter_id
      and c.status = 'published'
      and m.status = 'published'
  )
);

create policy progress_update_own
on public.reading_progress for update
to authenticated
using ((select auth.uid()) = user_id)
with check ((select auth.uid()) = user_id);

create policy progress_delete_own
on public.reading_progress for delete
to authenticated
using ((select auth.uid()) = user_id);

create policy creator_applications_read_own_or_admin
on public.creator_applications for select
to authenticated
using (
  user_id = (select auth.uid())
  or private.has_role('admin')
);

create policy creator_applications_submit_own
on public.creator_applications for insert
to authenticated
with check (
  user_id = (select auth.uid())
  and status = 'pending'
  and reviewed_by is null
  and reviewed_at is null
);

grant select on public.profiles, public.mangas, public.chapters, public.chapter_pages
to anon;

grant select, insert, update on public.profiles to authenticated;
grant select, insert, update, delete on public.mangas to authenticated;
grant select, insert, update, delete on public.chapters to authenticated;
grant select, insert, update, delete on public.chapter_pages to authenticated;
grant select, insert, delete on public.user_library to authenticated;
grant select, insert, update, delete on public.reading_progress to authenticated;
grant select, insert on public.creator_applications to authenticated;

commit;
