# Supabase — inventario inicial de V8LS

**Proyecto:** `flntphsyqfntunjmitmg`  
**Consulta:** 2026-11-29  
**Alcance:** inspección de solo lectura. No se ejecutó SQL ni se modificaron tablas, políticas, funciones, Auth o Storage.

## Tablas observadas

Todas las tablas listadas están en `public` y tienen RLS habilitado. El recuento observado fue 0 filas en cada una al momento de la consulta.

| Tabla | Columnas observadas (nombre exacto) | Clave primaria |
|---|---|---|
| `mangas` | `id`, `di_rotaerc`, `olutiTid`, `ripción csecDreated_at`, `ada troP` | `id` |
| `capitulos` | `didI`, `di_sagnamid`, `soremunmero uNero mucreated_atn`, `oluutit` | `didI` |
| `paginas` | `di_olutipacdi_olutipactulos ipacCid`, `numero`, `imagen` | `di_olutipacdi_olutipactulos ipacCid` + `numero` |
| `perfiles` | `diid`, `oirausu_erbmonre bmoncreated_at`, `loR`, `ne_odmaerC` | `diid` |
| `solicitudes_creador` | `diid`, `username_solicitud`, `ejasnem`, `odatse`, `di_oirausuario usne_idaercru`, `estado` | `diid` |

## Relaciones observadas

- `mangas.di_rotaerc` referencia `auth.users.id`.
- `capitulos.di_sagnamid` referencia `mangas.id`.
- `paginas.di_olutipacdi_olutipactulos ipacCid` referencia `capitulos.didI`.
- `perfiles.diid` referencia `auth.users.id`.
- `solicitudes_creador.di_oirausuario usne_idaercru` referencia `auth.users.id`.

Los nombres extraños se registran literalmente para evitar romper el esquema existente. Se recomienda normalizarlos mediante una migración planificada, no con renombres improvisados.

## Asesores de seguridad observados

1. **Advertencia importante:** `public.gestionar_solicitud_creador(p_solicitud_id uuid, p_estado text)` es una función `SECURITY DEFINER` ejecutable por `authenticated` a través de RPC. Debe revisarse el cuerpo, los controles de identidad/rol, `search_path` y los permisos efectivos. No se revocó ni alteró nada durante esta revisión.
2. La protección de contraseñas filtradas está deshabilitada en Auth. Activarla requiere una decisión de configuración y pruebas de acceso.
3. Se observaron 22 avisos de rendimiento relacionados con evaluación repetida de funciones de Auth en políticas RLS.
4. También hay avisos de políticas permisivas múltiples en varias tablas. Hay que revisar la intención de cada política antes de consolidarlas; no se deben borrar políticas solo para silenciar el asesor.

## Decisiones antes de migrar

- Obtener la definición SQL completa de cada política RLS y de la función `gestionar_solicitud_creador`.
- Verificar si la función RPC está limitada a administradores en su cuerpo y en sus grants.
- Definir una tabla de roles segura y un mecanismo de administración no controlado por el cliente.
- Diseñar nombres de columnas legibles en un esquema V8LS nuevo o migración compatible.
- Probar los cambios en un proyecto de desarrollo/entorno aislado antes de producción.
- Generar una migración versionada y un plan de reversión.

**Estado:** inventario inicial documentado; no es una auditoría de penetración ni una certificación de seguridad.
