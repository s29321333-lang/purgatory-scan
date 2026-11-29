# V8LS — Crear identidades de prueba en Supabase Auth

Proyecto exclusivo: `Purgatory-scan-dev` (`nulzkiyleggrdjhgynnb`).

## Por qué el paso es manual

Las herramientas conectadas permiten gestionar Postgres, pero no exponen la operación Auth Admin `createUser`. Supabase documenta que `auth.admin.createUser()` solo debe ejecutarse desde un entorno servidor y nunca desde el navegador porque requiere privilegios administrativos.

Referencia oficial: https://supabase.com/docs/reference/javascript/auth-admin-createuser

No insertar manualmente filas en `auth.users` ni copiar cuentas de producción.

## Crear las cinco cuentas

1. Abre el proyecto `Purgatory-scan-dev` en Supabase Dashboard.
2. Ve a **Authentication → Users → Add user**.
3. Crea cinco cuentas ficticias con direcciones de correo que controles o que sean alias de prueba válidos:
   - `lector_a`
   - `lector_b`
   - `creador_a`
   - `creador_b`
   - `admin_prueba`
4. Usa contraseñas únicas generadas para pruebas y no las compartas en el chat ni las guardes en GitHub.
5. Si el panel permite confirmar la cuenta automáticamente, úsalo solo para estas cuentas ficticias del proyecto de desarrollo.
6. Al crearse cada usuario, el trigger V8LS debe crear su perfil y asignarle inicialmente el rol `reader`.

## Asignar roles de prueba

Después de crear las cuentas, abre SQL Editor del proyecto de desarrollo y ejecuta el archivo `supabase/reference/v8ls_test_role_assignment_template.sql` después de sustituir los cinco correos por los que realmente creaste.

Asignaciones:
- lector_a → reader
- lector_b → reader
- creador_a → creator
- creador_b → creator
- admin_prueba → admin

El SQL aborta si falta alguna cuenta o si los correos no son únicos. No usar en producción.

## Comprobar creación automática

Ejecuta esta consulta de solo lectura en SQL Editor:

```sql
select u.email, p.username, r.role
from auth.users u
left join public.profiles p on p.user_id = u.id
left join private.user_roles r on r.user_id = u.id
where u.email in (
  'CORREO_LECTOR_A',
  'CORREO_LECTOR_B',
  'CORREO_CREADOR_A',
  'CORREO_CREADOR_B',
  'CORREO_ADMIN_PRUEBA'
)
order by u.email;
```

Debe devolver cinco filas, cada una con perfil y rol esperado.

## Después

Iniciar sesión por separado con cada cuenta y ejecutar la matriz RLS con sesiones independientes. No se considera aprobada la prueba hasta verificar operaciones permitidas y denegadas mediante JWT reales. El rol admin de prueba solo existe en este proyecto aislado.
