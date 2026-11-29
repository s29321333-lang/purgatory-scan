# V8LS — Modelo de datos propuesto (borrador)

> Estado: DISEÑO. No ejecutar en producción. No es una migración aplicada.
> Objetivo: construir V8LS en paralelo con V7, conservar los datos existentes y migrar solo después de validar compatibilidad.

## Principios

- Mantener las tablas V7 intactas durante la transición.
- Usar nombres nuevos, simples y consistentes en V8LS; no renombrar columnas heredadas automáticamente.
- UUID de Auth como identidad de usuario.
- Los roles son privilegios controlados por servidor; nunca confiar en `user_metadata` editable por el usuario.
- RLS en toda tabla expuesta; cada política debe expresar propiedad y permiso real.
- Separar contenido público, borradores privados y datos personales.
- No incluir mensajería directa en el primer lanzamiento; diseñarla más adelante con bloqueo, denuncia, moderación y límites adecuados para una comunidad con menores.

## Entidades iniciales

### 1. profiles
- `user_id uuid primary key references auth.users(id)`
- `username text unique not null`
- `display_name text`
- `bio text`
- `avatar_path text`
- `created_at timestamptz not null default now()`
- `updated_at timestamptz not null default now()`

Los roles se mantienen fuera de campos editables por el usuario. Se propone una tabla privada `private.user_roles` o claims administrados por un flujo administrativo seguro; la decisión final requiere validar el diseño de RPC y RLS.

### 2. user_roles (privada, no expuesta por Data API)
- `user_id uuid primary key references auth.users(id)`
- `role text not null check (role in ('reader','creator','admin'))`
- `granted_by uuid references auth.users(id)`
- `granted_at timestamptz not null default now()`

Solo operaciones administrativas verificadas pueden conceder o retirar roles. Ningún usuario puede modificar su propia fila.

### 3. mangas
- `id uuid primary key default gen_random_uuid()`
- `creator_id uuid not null references auth.users(id)`
- `slug text unique`
- `title text not null`
- `description text`
- `cover_path text`
- `status text not null default 'draft' check (status in ('draft','published','paused','archived'))`
- `created_at timestamptz not null default now()`
- `updated_at timestamptz not null default now()`
- `published_at timestamptz`

### 4. chapters
- `id uuid primary key default gen_random_uuid()`
- `manga_id uuid not null references mangas(id) on delete cascade`
- `chapter_number numeric(8,2) not null`
- `title text`
- `status text not null default 'draft' check (status in ('draft','published'))`
- `published_at timestamptz`
- `created_at timestamptz not null default now()`
- Unique: (`manga_id`, `chapter_number`)

### 5. chapter_pages
- `id uuid primary key default gen_random_uuid()`
- `chapter_id uuid not null references chapters(id) on delete cascade`
- `page_number integer not null check (page_number > 0)`
- `storage_path text not null`
- Unique: (`chapter_id`, `page_number`)

### 6. user_library
- `user_id uuid not null references auth.users(id) on delete cascade`
- `manga_id uuid not null references mangas(id) on delete cascade`
- `created_at timestamptz not null default now()`
- Primary key: (`user_id`, `manga_id`)

### 7. reading_progress
- `user_id uuid not null references auth.users(id) on delete cascade`
- `chapter_id uuid not null references chapters(id) on delete cascade`
- `last_page integer not null default 1 check (last_page > 0)`
- `updated_at timestamptz not null default now()`
- Primary key: (`user_id`, `chapter_id`)

### 8. creator_applications
- `id uuid primary key default gen_random_uuid()`
- `user_id uuid not null references auth.users(id)`
- `message text not null`
- `status text not null default 'pending' check (status in ('pending','approved','rejected'))`
- `reviewed_by uuid references auth.users(id)`
- `reviewed_at timestamptz`
- `created_at timestamptz not null default now()`

### 9. manga_comments (fase posterior)
- `id uuid primary key default gen_random_uuid()`
- `manga_id uuid not null references mangas(id) on delete cascade`
- `user_id uuid not null references auth.users(id)`
- `body text not null`
- `status text not null default 'visible' check (status in ('visible','hidden','removed'))`
- `created_at timestamptz not null default now()`
- `updated_at timestamptz not null default now()`

Comentarios de página/capítulo se añaden después de definir moderación, denuncias, bloqueo y retención.

## Acceso y políticas previstas

- Visitantes: leer solo mangas/capítulos/páginas publicados.
- Lectores: administrar solo su biblioteca y progreso; crear comentarios bajo límites y controles de moderación.
- Creadores: administrar únicamente mangas propios; publicar según rol vigente y reglas de contenido.
- Administradores: moderación y gestión de roles mediante operaciones auditables.
- Borradores: nunca visibles públicamente.
- Storage: separar archivos públicos publicados de cargas privadas/borradores. Validar MIME, tamaño, propietario y rutas; no permitir que un bucket público convierta borradores en públicos.
- Vistas: si se usan, evaluar `security_invoker = true` y permisos.
- Funciones privilegiadas: esquema privado, `search_path` seguro, referencias calificadas y EXECUTE mínimo.

## Orden recomendado de implementación

1. Crear esquema V8LS en entorno de prueba, sin tocar V7.
2. Crear perfiles/roles y probar altas, lectura propia y denegación de autoascenso.
3. Crear catálogo, capítulos y páginas con RLS y estados de publicación.
4. Añadir biblioteca y progreso.
5. Probar Storage y rutas de carga.
6. Migrar datos V7 con mapeo explícito, validación de conteos y rollback.
7. Activar V8LS solo después de pruebas de seguridad y aceptación.

## Criterios para aprobar la migración

- Cero pérdida de mangas, capítulos o páginas existentes.
- Un lector no puede leer borradores ni modificar roles.
- Un creador no puede editar contenido de otro creador.
- Un usuario no puede leer biblioteca/progreso ajenos.
- Las rutas privadas de Storage no son accesibles públicamente.
- Las operaciones administrativas quedan verificadas y auditables.
