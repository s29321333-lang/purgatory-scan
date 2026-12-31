# V8LS — confirmación del trigger de perfiles

Consulta de solo lectura realizada el 2026-11-29.

Se encontró el trigger `crear_perfil_al_registrarse` en `auth.users`:
- Evento: `INSERT`
- Momento: `AFTER`
- Función: `crear_perfil_nuevo_usuario()`

Esto confirma que el perfil se crea automáticamente después del registro en Auth. La función asigna inicialmente el rol `lector`. No se observaron triggers adicionales sobre `public.perfiles` en la consulta realizada.

**Implicación para V8LS:** conservar la creación automática de perfil como flujo base, pero impedir que el cliente cambie el rol. La promoción a creador/admin debe ocurrir solo mediante una operación de servidor protegida y auditada.

No se hicieron cambios en Supabase.
