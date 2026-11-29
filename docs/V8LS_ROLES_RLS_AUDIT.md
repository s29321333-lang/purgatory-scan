# V8LS — revisión profunda de roles, RPC y RLS

**Fecha:** 2026-11-29  
**Proyecto Supabase:** `flntphsyqfntunjmitmg`  
**Modo:** solo lectura; no se alteró la base de datos.

## 1. Función `gestionar_solicitud_creador`

La función está declarada `SECURITY DEFINER`, fija `search_path = public` y concede `EXECUTE` a `authenticated` y `service_role`.

El cuerpo inspeccionado:
- Rechaza llamadas sin `auth.uid()`.
- Comprueba que el perfil del usuario tenga `loR = 'admin'`.
- Solo acepta `aprobada` o `rechazada`.
- Bloquea la solicitud seleccionada con `FOR UPDATE`.
- Actualiza el estado y, al aprobar, cambia el perfil del solicitante a `creador`.

**Evaluación:** el acceso EXECUTE de usuarios autenticados no demuestra por sí solo una escalada de privilegios, porque el cuerpo comprueba el rol admin antes de actualizar. Sin embargo, es una función privilegiada expuesta por RPC y merece endurecimiento. El `search_path` fijo en `public` debe cambiarse a una ruta segura mínima (por ejemplo, vacía con referencias totalmente cualificadas) y los permisos EXECUTE deben limitarse según el flujo de administración real. Antes de tocarla, hay que verificar el mecanismo que crea y protege los perfiles admin.

## 2. Funciones auxiliares

- `es_creador(uuid)` es SQL `STABLE`, `SECURITY INVOKER`, con `search_path` vacío y referencias a `public.perfiles` cualificadas. No se observó privilegio elevado.
- `crear_perfil_nuevo_usuario()` es un trigger `SECURITY DEFINER` que crea un perfil con rol inicial `lector` y toma el nombre de usuario de metadatos o del correo. La función fija `search_path = public`. Se debe confirmar el trigger asociado y revisar el control de cambios de rol; el nombre de usuario no debe usarse para autorización.

## 3. Hallazgos de políticas RLS

- La tabla `perfiles` solo muestra una política SELECT para que cada usuario lea su propio perfil. No se observó política UPDATE/INSERT/DELETE para usuarios autenticados en esa tabla. Esto es positivo para evitar que un usuario cambie directamente su rol, pero debe probarse con sesiones reales.
- Las políticas administrativas de INSERT/UPDATE/DELETE de `mangas`, `capitulos` y `paginas` comparan `auth.uid()` contra un UUID fijo en la propia política. Esto crea dependencia de una identidad concreta y no centraliza el control en el perfil/rol. Debe migrarse con cuidado a una comprobación de rol administrada en servidor, sin quitar el acceso válido antes de tener pruebas.
- Las políticas de creador en las tablas de contenido consultan `perfiles.loR = 'creador'` y, en general, comprueban que el manga pertenezca al usuario.
- La política de INSERT de mangas comprueba propietario y `es_creador(auth.uid())`.
- Las solicitudes permiten INSERT si el ID del solicitante coincide con `auth.uid()`; la lectura se limita al dueño o al administrador. No se observó política UPDATE/DELETE para solicitudes en el conjunto revisado.
- Las políticas de lectura de mangas, capítulos y páginas permiten SELECT público. Esto parece coherente con un catálogo abierto, pero debe alinearse con estados de borrador/privado antes de V8LS.

## 4. Permisos RPC observados

`gestionar_solicitud_creador` tiene EXECUTE para `authenticated`, `service_role` y `postgres`. El control de administrador está dentro de la función, pero mantener el RPC accesible a todo usuario autenticado aumenta la superficie expuesta y mantiene el aviso del asesor.

## 5. Recomendaciones antes de cambios

1. Confirmar qué cuenta/identidad administra el rol admin y cómo se otorga inicialmente.
2. Revisar los triggers vinculados a `crear_perfil_nuevo_usuario`.
3. Probar explícitamente con cuentas lector, creador, administrador y anónima.
4. Preparar una migración versionada para endurecer `SECURITY DEFINER`, permisos EXECUTE y políticas administrativas.
5. Probar la migración en un proyecto de desarrollo o copia aislada antes de producción.
6. No permitir al cliente actualizar `perfiles.loR` ni escribir roles en metadatos editables.
7. Decidir qué mangas son públicos y cuáles permanecen en borrador/privados.

## 6. Conclusión

No se identificó en el cuerpo revisado de `gestionar_solicitud_creador` una ruta directa para que cualquier usuario autenticado se apruebe a sí mismo: la función exige que el llamante ya sea admin. Sí hay deuda de endurecimiento y una arquitectura administrativa basada parcialmente en un UUID fijo. El sistema requiere pruebas de autorización y una migración planificada antes de activar funciones sociales o abrir la publicación de contenido.

**No se ejecutó ninguna corrección en producción durante esta auditoría.**
