# V8LS — Estado de la primera migración de desarrollo

**Fecha:** 2026-11-29  
**Proyecto:** `Purgatory-scan-dev`  
**Project ref:** `nulzkiyleggrdjhgynnb`  
**Entorno:** desarrollo aislado; producción no modificada.

## Resultado

La migración inicial `v8ls_initial_core` se aplicó correctamente. Después se aplicaron `v8ls_foreign_key_indexes` y `v8ls_explicit_privileges`.

## Estructura creada

Tablas públicas con RLS habilitado:
- `profiles`
- `mangas`
- `chapters`
- `chapter_pages`
- `user_library`
- `reading_progress`
- `creator_applications`

Tabla privada:
- `private.user_roles` — RLS habilitado, sin políticas y sin privilegios directos para `anon` ni `authenticated`. La ausencia de políticas es intencional: el cliente no puede leer ni modificar asignaciones de rol.

Funciones privadas:
- `private.has_role(text)` — SECURITY DEFINER, `search_path = ''`, consulta solo el rol de `auth.uid()`; EXECUTE limitado a los roles que necesitan evaluar políticas.
- `private.handle_new_user()` — SECURITY DEFINER, `search_path = ''`; crea perfil y rol inicial `reader` cuando Auth registra una cuenta. Sin EXECUTE directo para clientes.

## Permisos efectivos verificados

- `anon`: SELECT únicamente en perfiles públicos, mangas, capítulos y páginas; sin INSERT/UPDATE/DELETE.
- `authenticated`: permisos limitados por tabla a las operaciones necesarias; RLS decide qué filas puede usar.
- `service_role`: acceso completo a las tablas públicas para operaciones exclusivamente de servidor; nunca exponer su clave en el navegador.
- `anon` y `authenticated`: sin SELECT directo sobre `private.user_roles`.

Se detectaron permisos predeterminados más amplios en la primera revisión. Se corrigieron con una migración explícita de revocación y concesión mínima, y luego se verificó la matriz efectiva de privilegios.

## Políticas verificadas

- `profiles`: 3 políticas.
- `mangas`: 4 políticas.
- `chapters`: 4 políticas.
- `chapter_pages`: 4 políticas.
- `user_library`: 3 políticas.
- `reading_progress`: 4 políticas.
- `creator_applications`: 2 políticas.

Las políticas restringen perfiles, biblioteca y progreso al propietario; el contenido de creadores se limita a sus propias obras; los visitantes solo pueden leer contenido publicado.

## Asesores

- Seguridad: solo aviso informativo `rls_enabled_no_policy` sobre `private.user_roles`. Es esperado porque la tabla es privada, no tiene permisos de cliente y debe permanecer inaccesible directamente.
- Rendimiento: los índices aparecen como no utilizados porque la base está vacía y todavía no hay consultas reales. Se añadieron índices de cobertura para las claves foráneas que el asesor señaló inicialmente.

## Lo que todavía NO se ha probado

- Inicio de sesión real con cinco cuentas independientes.
- Denegación de autoascenso de rol bajo sesiones autenticadas reales.
- Aislamiento creador A / creador B con peticiones Data API.
- Acceso real a Storage y validación de MIME/tamaño.
- Flujo administrativo de aprobación de solicitudes.

No crear contenido real ni activar la aplicación contra este esquema hasta completar esas pruebas.

## Siguiente fase

Preparar identidades ficticias dentro de desarrollo y ejecutar la matriz de RLS con sesiones independientes. Revisar y probar también Storage antes de integrar frontend. No modificar `main` ni producción.
