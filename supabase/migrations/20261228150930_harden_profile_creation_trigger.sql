create or replace function public.crear_perfil_nuevo_usuario()
returns trigger
language plpgsql
security definer
set search_path = ''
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
revoke all on function public.crear_perfil_nuevo_usuario() from public, anon, authenticated;
