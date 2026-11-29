-- V8LS Storage buckets and object-level RLS policies
-- Target: Purgatory-scan-dev only during validation.
-- Path convention for creator drafts: <creator_uuid>/<manga_uuid>/<filename>
-- Never expose a service_role/secret key in client code.

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values
  ('manga-drafts', 'manga-drafts', false, 15728640,
   array['image/jpeg','image/png','image/webp','image/gif']),
  ('manga-published', 'manga-published', true, 15728640,
   array['image/jpeg','image/png','image/webp','image/gif'])
on conflict (id) do update
set name = excluded.name,
    public = excluded.public,
    file_size_limit = excluded.file_size_limit,
    allowed_mime_types = excluded.allowed_mime_types;

create policy "v8ls_drafts_select_owner_or_admin"
on storage.objects for select to authenticated
using (
  bucket_id = 'manga-drafts'
  and (
    private.has_role('admin')
    or (
      private.has_role('creator')
      and (storage.foldername(name))[1] = (select auth.uid())::text
      and exists (
        select 1 from public.mangas m
        where m.id::text = (storage.foldername(name))[2]
          and m.creator_id = (select auth.uid())
      )
    )
  )
);

create policy "v8ls_drafts_insert_owner_or_admin"
on storage.objects for insert to authenticated
with check (
  bucket_id = 'manga-drafts'
  and (
    private.has_role('admin')
    or (
      private.has_role('creator')
      and (storage.foldername(name))[1] = (select auth.uid())::text
      and exists (
        select 1 from public.mangas m
        where m.id::text = (storage.foldername(name))[2]
          and m.creator_id = (select auth.uid())
      )
    )
  )
);

create policy "v8ls_drafts_update_owner_or_admin"
on storage.objects for update to authenticated
using (
  bucket_id = 'manga-drafts'
  and (
    private.has_role('admin')
    or (
      private.has_role('creator')
      and (storage.foldername(name))[1] = (select auth.uid())::text
      and exists (
        select 1 from public.mangas m
        where m.id::text = (storage.foldername(name))[2]
          and m.creator_id = (select auth.uid())
      )
    )
  )
)
with check (
  bucket_id = 'manga-drafts'
  and (
    private.has_role('admin')
    or (
      private.has_role('creator')
      and (storage.foldername(name))[1] = (select auth.uid())::text
      and exists (
        select 1 from public.mangas m
        where m.id::text = (storage.foldername(name))[2]
          and m.creator_id = (select auth.uid())
      )
    )
  )
);

create policy "v8ls_drafts_delete_owner_or_admin"
on storage.objects for delete to authenticated
using (
  bucket_id = 'manga-drafts'
  and (
    private.has_role('admin')
    or (
      private.has_role('creator')
      and (storage.foldername(name))[1] = (select auth.uid())::text
      and exists (
        select 1 from public.mangas m
        where m.id::text = (storage.foldername(name))[2]
          and m.creator_id = (select auth.uid())
      )
    )
  )
);

create policy "v8ls_published_admin_select"
on storage.objects for select to authenticated
using (bucket_id = 'manga-published' and private.has_role('admin'));

create policy "v8ls_published_admin_insert"
on storage.objects for insert to authenticated
with check (bucket_id = 'manga-published' and private.has_role('admin'));

create policy "v8ls_published_admin_update"
on storage.objects for update to authenticated
using (bucket_id = 'manga-published' and private.has_role('admin'))
with check (bucket_id = 'manga-published' and private.has_role('admin'));

create policy "v8ls_published_admin_delete"
on storage.objects for delete to authenticated
using (bucket_id = 'manga-published' and private.has_role('admin'));
