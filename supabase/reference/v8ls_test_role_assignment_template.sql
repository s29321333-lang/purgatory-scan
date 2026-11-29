-- TEMPLATE ONLY: replace the five email placeholders before running.
-- Run ONLY in Purgatory-scan-dev SQL Editor after creating the users in Auth.
-- Never run against production. This updates only private test-role assignments.

begin;

do $$
declare
  v_reader_a uuid;
  v_reader_b uuid;
  v_creator_a uuid;
  v_creator_b uuid;
  v_admin uuid;
begin
  select id into v_reader_a from auth.users where email = 'CORREO_LECTOR_A';
  select id into v_reader_b from auth.users where email = 'CORREO_LECTOR_B';
  select id into v_creator_a from auth.users where email = 'CORREO_CREADOR_A';
  select id into v_creator_b from auth.users where email = 'CORREO_CREADOR_B';
  select id into v_admin from auth.users where email = 'CORREO_ADMIN_PRUEBA';

  if v_reader_a is null or v_reader_b is null or v_creator_a is null
     or v_creator_b is null or v_admin is null then
    raise exception 'Falta una o más cuentas de prueba. No se modificó ningún rol.';
  end if;

  if (select count(distinct id) from auth.users
      where email in ('CORREO_LECTOR_A','CORREO_LECTOR_B','CORREO_CREADOR_A','CORREO_CREADOR_B','CORREO_ADMIN_PRUEBA')) <> 5 then
    raise exception 'Los cinco correos deben corresponder a cinco usuarios distintos.';
  end if;

  update private.user_roles set role = 'reader', granted_by = null, granted_at = now()
    where user_id in (v_reader_a, v_reader_b);
  update private.user_roles set role = 'creator', granted_by = null, granted_at = now()
    where user_id in (v_creator_a, v_creator_b);
  update private.user_roles set role = 'admin', granted_by = null, granted_at = now()
    where user_id = v_admin;

  if (select count(*) from private.user_roles
      where user_id in (v_reader_a, v_reader_b, v_creator_a, v_creator_b, v_admin)) <> 5 then
    raise exception 'No existen las cinco filas de rol iniciales; revisa el trigger de registro.';
  end if;
end $$;

commit;
