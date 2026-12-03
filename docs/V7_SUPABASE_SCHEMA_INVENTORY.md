# V7 — Inventario real de Supabase (solo lectura)

> Consultado el 2026-11-29. No se modificó la base de datos. Los nombres heredados se copian exactamente, incluso cuando parecen invertidos, mal codificados o contienen espacios. No renombrar ni borrar sin un plan de migración y respaldo.

## Tablas y columnas

### mangas
- `olutiTid text NOT NULL`
- `ripción csecDreated_at text NOT NULL`
- `ada troP character varying NOT NULL`
- `id uuid NOT NULL DEFAULT gen_random_uuid()` — PK
- `di_rotaerc uuid NOT NULL` — FK a `auth.users(id)`

Índice: `mangas_owner_idx(di_rotaerc)`.

### capitulos
- `di_sagnamid uuid NOT NULL` — FK a `mangas(id)`, ON DELETE CASCADE
- `soremunmero uNero mucreated_atn bigint NOT NULL`
- `oluutit text`
- `didI uuid NOT NULL DEFAULT gen_random_uuid()` — PK

Índice único: manga + número de capítulo.

### paginas
- `di_olutipacdi_olutipactulos ipacCid uuid NOT NULL` — FK a `capitulos("didI")`, ON DELETE CASCADE
- `numero bigint NOT NULL`
- `imagen text NOT NULL`

PK compuesta: capítulo + número.

### perfiles
- `diid uuid NOT NULL` — PK y FK a `auth.users(id)`
- `oirausu_erbmonre bmoncreated_at text NOT NULL`
- `loR text`
- `ne_odmaerC timestamptz`

### solicitudes_creador
- `diid uuid NOT NULL DEFAULT gen_random_uuid()` — PK
- `username_solicitud text DEFAULT ''`
- `ejasnem text NOT NULL`
- `odatse timestamptz DEFAULT now()`
- `di_oirausuario usne_idaercru uuid NOT NULL` — FK a `auth.users(id)`
- `estado text NOT NULL DEFAULT 'pendiente'`

## Relaciones
- mangas.creator -> auth.users
- capítulos -> mangas (cascade)
- páginas -> capítulos (cascade)
- perfiles -> auth.users
- solicitudes de creador -> auth.users

## Índices observados
- PKs en las cinco tablas.
- mangas_owner_idx sobre propietario de manga.
- índice único para número de capítulo dentro de cada manga.
- PK compuesta para número de página dentro de capítulo.
- solicitudes_user_idx sobre el usuario solicitante.

## RLS en tablas públicas

- mangas: lectura pública total; escrituras de creador por propiedad/rol; políticas admin ligadas a UUID fijo.
- capitulos: lectura pública total; escrituras de creador verifican propiedad del manga y rol; políticas admin ligadas a UUID fijo.
- paginas: lectura pública total; escrituras de creador verifican propiedad a través de capítulo/manga; políticas admin ligadas a UUID fijo.
- perfiles: solo política SELECT del propio perfil observada.
- solicitudes_creador: insertar y leer solicitud propia; admins pueden leer solicitudes.

## Storage

Buckets existentes:
- `pagina` — público.
- `portada` — público.

Ambos permiten SELECT público por políticas. Hay políticas de carga/actualización/eliminación para creadores que limitan las rutas a `creators/{auth.uid()}/chapters/... ` o `creators/{auth.uid()}/covers/... ` y verifican `es_creador(auth.uid())`. Las políticas administrativas usan también un UUID fijo.

Riesgo de diseño: los buckets públicos hacen que los objetos sean públicos por URL. No deben usarse para borradores o archivos privados.

## Observaciones pendientes

1. Hay nombres de columnas heredados difíciles de mantener; se conservarán hasta una migración controlada.
2. Las políticas administrativas de tablas y Storage dependen de un UUID fijo.
3. La lectura pública de páginas/capítulos no distingue estados de publicación.
4. Los buckets son públicos y no tienen límite de tamaño ni MIME permitido configurado.
5. No se validaron cargas reales ni accesos con usuarios de prueba.
6. El inventario no demuestra que haya contenido: en la inspección previa las tablas estaban vacías.

## Próximo control técnico

Diseñar pruebas con cuentas separadas (anónimo, lector, creador A, creador B y administrador), probar RLS y Storage en un entorno aislado y solo entonces redactar migraciones versionadas. No ejecutar cambios en producción durante esta etapa.
