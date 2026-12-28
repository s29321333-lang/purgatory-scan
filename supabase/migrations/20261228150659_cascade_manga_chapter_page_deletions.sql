begin;
alter table public.capitulos drop constraint if exists capitulos_di_sagnamid_fkey;
alter table public.capitulos add constraint capitulos_manga_id_fkey foreign key(manga_id) references public.mangas(id) on delete cascade;
alter table public.paginas drop constraint if exists paginas_capitulo_fkey;
alter table public.paginas add constraint paginas_capitulo_id_fkey foreign key(capitulo_id) references public.capitulos(id) on delete cascade;
commit;