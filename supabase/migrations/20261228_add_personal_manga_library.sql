begin;
create table if not exists public.biblioteca (
 usuario_id uuid not null references auth.users(id) on delete cascade,
 manga_id uuid not null references public.mangas(id) on delete cascade,
 creado_en timestamptz not null default now(),
 primary key(usuario_id,manga_id)
);
alter table public.biblioteca enable row level security;
drop policy if exists biblioteca_ver_propia on public.biblioteca;
drop policy if exists biblioteca_agregar_propia on public.biblioteca;
drop policy if exists biblioteca_quitar_propia on public.biblioteca;
create policy biblioteca_ver_propia on public.biblioteca for select to authenticated using ((select auth.uid())=usuario_id);
create policy biblioteca_agregar_propia on public.biblioteca for insert to authenticated with check ((select auth.uid())=usuario_id);
create policy biblioteca_quitar_propia on public.biblioteca for delete to authenticated using ((select auth.uid())=usuario_id);
grant select,insert,delete on public.biblioteca to authenticated;
commit;