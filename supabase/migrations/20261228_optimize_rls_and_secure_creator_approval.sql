-- Optimize RLS evaluation and make creator approval use caller privileges.
begin;
-- Drop legacy permissive policies and replace with combined admin/creator policies.
drop policy if exists admin_delete_paginas on public.capitulos;
drop policy if exists admin_insert_capitulos on public.capitulos;
drop policy if exists admin_update_paginas on public.capitulos;
drop policy if exists creador_actualizar_capitulo on public.capitulos;
drop policy if exists creador_eliminar_capitulo on public.capitulos;
drop policy if exists creador_insertar_capitulo on public.capitulos;
drop policy if exists admin_delete_mangas on public.mangas;
drop policy if exists admin_insert_mangas on public.mangas;
drop policy if exists admin_update_mangas on public.mangas;
drop policy if exists creador_actualizar_manga on public.mangas;
drop policy if exists creador_eliminar_manga on public.mangas;
drop policy if exists creador_insertar_manga on public.mangas;
drop policy if exists admin_delete_paginas on public.paginas;
drop policy if exists admin_insert_paginas on public.paginas;
drop policy if exists admin_update_paginas on public.paginas;
drop policy if exists creador_actualizar_pagina on public.paginas;
drop policy if exists creador_eliminar_pagina on public.paginas;
drop policy if exists creador_insertar_pagina on public.paginas;
drop policy if exists usuarios_ver_su_perfil on public.perfiles;
drop policy if exists admin_ver_solicitudes on public.solicitudes_creador;
drop policy if exists lector_ver_su_solicitud on public.solicitudes_creador;

create policy mangas_insertar_admin_o_creador on public.mangas for insert to authenticated
with check ((select auth.uid())='2ccf3176-19a9-4541-9790-8fd665185fb1'::uuid or ((select auth.uid())=creador_id and exists(select 1 from public.perfiles p where p.id=(select auth.uid()) and p.rol='creador')));
create policy mangas_actualizar_admin_o_creador on public.mangas for update to authenticated
using ((select auth.uid())='2ccf3176-19a9-4541-9790-8fd665185fb1'::uuid or ((select auth.uid())=creador_id and exists(select 1 from public.perfiles p where p.id=(select auth.uid()) and p.rol='creador')))
with check ((select auth.uid())='2ccf3176-19a9-4541-9790-8fd665185fb1'::uuid or ((select auth.uid())=creador_id and exists(select 1 from public.perfiles p where p.id=(select auth.uid()) and p.rol='creador')));
create policy mangas_eliminar_admin_o_creador on public.mangas for delete to authenticated
using ((select auth.uid())='2ccf3176-19a9-4541-9790-8fd665185fb1'::uuid or ((select auth.uid())=creador_id and exists(select 1 from public.perfiles p where p.id=(select auth.uid()) and p.rol='creador')));

create policy capitulos_insertar_admin_o_creador on public.capitulos for insert to authenticated
with check ((select auth.uid())='2ccf3176-19a9-4541-9790-8fd665185fb1'::uuid or exists(select 1 from public.mangas m join public.perfiles p on p.id=(select auth.uid()) where m.id=manga_id and m.creador_id=(select auth.uid()) and p.rol='creador'));
create policy capitulos_actualizar_admin_o_creador on public.capitulos for update to authenticated
using ((select auth.uid())='2ccf3176-19a9-4541-9790-8fd665185fb1'::uuid or exists(select 1 from public.mangas m join public.perfiles p on p.id=(select auth.uid()) where m.id=manga_id and m.creador_id=(select auth.uid()) and p.rol='creador'))
with check ((select auth.uid())='2ccf3176-19a9-4541-9790-8fd665185fb1'::uuid or exists(select 1 from public.mangas m join public.perfiles p on p.id=(select auth.uid()) where m.id=manga_id and m.creador_id=(select auth.uid()) and p.rol='creador'));
create policy capitulos_eliminar_admin_o_creador on public.capitulos for delete to authenticated
using ((select auth.uid())='2ccf3176-19a9-4541-9790-8fd665185fb1'::uuid or exists(select 1 from public.mangas m join public.perfiles p on p.id=(select auth.uid()) where m.id=manga_id and m.creador_id=(select auth.uid()) and p.rol='creador'));

create policy paginas_insertar_admin_o_creador on public.paginas for insert to authenticated
with check ((select auth.uid())='2ccf3176-19a9-4541-9790-8fd665185fb1'::uuid or exists(select 1 from public.capitulos c join public.mangas m on m.id=c.manga_id join public.perfiles p on p.id=(select auth.uid()) where c.id=capitulo_id and m.creador_id=(select auth.uid()) and p.rol='creador'));
create policy paginas_actualizar_admin_o_creador on public.paginas for update to authenticated
using ((select auth.uid())='2ccf3176-19a9-4541-9790-8fd665185fb1'::uuid or exists(select 1 from public.capitulos c join public.mangas m on m.id=c.manga_id join public.perfiles p on p.id=(select auth.uid()) where c.id=capitulo_id and m.creador_id=(select auth.uid()) and p.rol='creador'))
with check ((select auth.uid())='2ccf3176-19a9-4541-9790-8fd665185fb1'::uuid or exists(select 1 from public.capitulos c join public.mangas m on m.id=c.manga_id join public.perfiles p on p.id=(select auth.uid()) where c.id=capitulo_id and m.creador_id=(select auth.uid()) and p.rol='creador'));
create policy paginas_eliminar_admin_o_creador on public.paginas for delete to authenticated
using ((select auth.uid())='2ccf3176-19a9-4541-9790-8fd665185fb1'::uuid or exists(select 1 from public.capitulos c join public.mangas m on m.id=c.manga_id join public.perfiles p on p.id=(select auth.uid()) where c.id=capitulo_id and m.creador_id=(select auth.uid()) and p.rol='creador'));

create policy perfiles_ver_propios_o_admin on public.perfiles for select to authenticated
using ((select auth.uid())=id or (select auth.uid())='2ccf3176-19a9-4541-9790-8fd665185fb1'::uuid);
create policy perfiles_actualizar_admin on public.perfiles for update to authenticated
using ((select auth.uid())='2ccf3176-19a9-4541-9790-8fd665185fb1'::uuid)
with check ((select auth.uid())='2ccf3176-19a9-4541-9790-8fd665185fb1'::uuid);
create policy solicitudes_ver_propias_o_admin on public.solicitudes_creador for select to authenticated
using ((select auth.uid())=usuario_id or (select auth.uid())='2ccf3176-19a9-4541-9790-8fd665185fb1'::uuid);
create policy solicitudes_actualizar_admin on public.solicitudes_creador for update to authenticated
using ((select auth.uid())='2ccf3176-19a9-4541-9790-8fd665185fb1'::uuid)
with check ((select auth.uid())='2ccf3176-19a9-4541-9790-8fd665185fb1'::uuid);

alter policy lector_crear_solicitud on public.solicitudes_creador
with check ((select auth.uid())=usuario_id);

create or replace function public.es_creador(p_uid uuid)
returns boolean language sql stable security invoker set search_path=''
as $function$
select p_uid=(select auth.uid()) and exists(select 1 from public.perfiles p where p.id=p_uid and p.rol='creador');
$function$;
revoke all on function public.es_creador(uuid) from public,anon;
grant execute on function public.es_creador(uuid) to authenticated;

create or replace function public.gestionar_solicitud_creador(p_solicitud_id uuid,p_estado text)
returns void language plpgsql security invoker set search_path=''
as $function$
declare v_usuario_id uuid; v_estado text:=lower(trim(coalesce(p_estado,'')));
begin
 if (select auth.uid()) is distinct from '2ccf3176-19a9-4541-9790-8fd665185fb1'::uuid then raise exception 'No tienes permisos de administrador'; end if;
 if v_estado not in ('aprobada','rechazada') then raise exception 'Estado de solicitud no válido'; end if;
 select s.usuario_id into v_usuario_id from public.solicitudes_creador s where s.id=p_solicitud_id for update;
 if v_usuario_id is null then raise exception 'Solicitud no encontrada'; end if;
 update public.solicitudes_creador set estado=v_estado where id=p_solicitud_id;
 if v_estado='aprobada' then update public.perfiles set rol='creador' where id=v_usuario_id; end if;
end;
$function$;
revoke all on function public.gestionar_solicitud_creador(uuid,text) from public,anon;
grant execute on function public.gestionar_solicitud_creador(uuid,text) to authenticated;
commit;
