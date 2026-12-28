-- Normalize malformed legacy identifiers without dropping or recreating data.
-- Applied transactionally to Supabase project flntphsyqfntunjmitmg.

begin;

alter table public.mangas rename column "olutiTid" to titulo;
alter table public.mangas rename column "ripción csecDreated_at" to descripcion;
alter table public.mangas rename column "ada troP" to portada;
alter table public.mangas rename column "di_rotaerc" to creador_id;

alter table public.capitulos rename column "di_sagnamid" to manga_id;
alter table public.capitulos rename column "soremunmero uNero mucreated_atn" to numero;
alter table public.capitulos rename column "oluutit" to titulo;
alter table public.capitulos rename column "didI" to id;

alter table public.paginas rename column "di_olutipacdi_olutipactulos ipacCid" to capitulo_id;

alter table public.perfiles rename column "diid" to id;
alter table public.perfiles rename column "oirausu_erbmonre bmoncreated_at" to nombre_usuario;
alter table public.perfiles rename column "loR" to rol;
alter table public.perfiles rename column "ne_odmaerC" to creado_en;

alter table public.solicitudes_creador rename column "diid" to id;
alter table public.solicitudes_creador rename column "ejasnem" to mensaje;
alter table public.solicitudes_creador rename column "odatse" to creado_en;
alter table public.solicitudes_creador rename column "di_oirausuario usne_idaercru" to usuario_id;

update public.perfiles set creado_en = now() where creado_en is null;
alter table public.perfiles alter column creado_en set default now();
alter table public.perfiles alter column creado_en set not null;

create or replace function public.es_creador(p_uid uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $function$
  select exists (
    select 1 from public.perfiles p
    where p.id = p_uid and p.rol = 'creador'
  );
$function$;

create or replace function public.crear_perfil_nuevo_usuario()
returns trigger
language plpgsql
security definer
set search_path = 'public'
as $function$
begin
  insert into public.perfiles (id, nombre_usuario, rol, creado_en)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'username',
             split_part(coalesce(new.email, 'usuario'), '@', 1)),
    'lector',
    now()
  )
  on conflict (id) do nothing;
  return new;
end;
$function$;

create or replace function public.gestionar_solicitud_creador(
  p_solicitud_id uuid,
  p_estado text
)
returns void
language plpgsql
security definer
set search_path = 'public'
as $function$
declare
  v_usuario_id uuid;
  v_estado text := lower(trim(coalesce(p_estado, '')));
begin
  if auth.uid() is null or not exists (
    select 1 from public.perfiles p
    where p.id = auth.uid() and p.rol = 'admin'
  ) then
    raise exception 'No tienes permisos de administrador';
  end if;

  if v_estado not in ('aprobada', 'rechazada') then
    raise exception 'Estado de solicitud no válido';
  end if;

  select s.usuario_id into v_usuario_id
  from public.solicitudes_creador s
  where s.id = p_solicitud_id
  for update;

  if v_usuario_id is null then
    raise exception 'Solicitud no encontrada';
  end if;

  update public.solicitudes_creador
  set estado = v_estado
  where id = p_solicitud_id;

  if v_estado = 'aprobada' then
    update public.perfiles set rol = 'creador' where id = v_usuario_id;
  end if;
end;
$function$;

commit;
