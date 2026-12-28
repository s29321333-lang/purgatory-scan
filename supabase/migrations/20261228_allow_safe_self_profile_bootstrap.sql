begin;
drop policy if exists perfiles_insertar_propios_lector on public.perfiles;
create policy perfiles_insertar_propios_lector on public.perfiles
for insert to authenticated
with check ((select auth.uid()) = id and rol = 'lector');
grant select, insert, update on public.perfiles to authenticated;
commit;