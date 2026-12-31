# PROJECT FORGE — PURGATORY SCAN V8LS

**Estado:** preparación técnica en rama `v8ls`  
**Base:** rama `main` (V7 preservada)  
**Principio:** no desplegar ni modificar datos de producción hasta completar revisión, pruebas y aprobación.

## 1. Producto

Purgatory Scan evoluciona de lector/biblioteca a una plataforma de manga donde lectores y creadores tienen protagonismo equivalente. La identidad visual conserva el contraste oscuro y dorado como inspiración, pero V8LS tendrá una arquitectura modular y una experiencia propia, priorizando móvil.

## 2. Auditoría inicial de V7

Inspección estática de `index.html`, `manifest.json` y `sw.js` en esta rama:

- La interfaz de V7 está concentrada en un único HTML grande, con estilos, autenticación, catálogo, lector y panel mezclados.
- `renderLibrary()` es un marcador de posición: no guarda ni muestra favoritos reales.
- El HTML carga Supabase JS desde CDN y contiene la URL del proyecto y una clave publishable. Una clave publishable/anon puede estar en el cliente; una clave service-role o secret nunca.
- Hay una constante de ID de administrador en el navegador. Ocultar botones con ella no constituye autorización. La autoridad debe residir en políticas RLS y operaciones de servidor.
- La aplicación intenta asignar roles desde el cliente después de aprobar solicitudes. Esa lógica no debe ser la fuente de verdad para permisos.
- Los nombres de columnas actuales están parcialmente ofuscados/inconsistentes. No se deben reemplazar a ciegas ni migrar hasta documentar el esquema real.
- `manifest.json` existe, pero el HTML inspeccionado no incluye una referencia `rel="manifest"`.
- `sw.js` usa un nombre de caché V5 y aplica una estrategia genérica de caché a todas las solicitudes GET. Debe revisarse antes de confiarle datos autenticados.
- La base de datos tiene RLS habilitado en las tablas revisadas, pero hay advertencias de seguridad/rendimiento pendientes de analizar. No se consideran resueltas por esta auditoría.

## 3. Reglas de seguridad no negociables

1. Nunca incluir service-role keys, secret keys, tokens privados ni contraseñas en archivos públicos.
2. Los roles se validan en el servidor/base de datos; el cliente solo refleja permisos ya concedidos.
3. No confiar en `user_metadata` para autorización. Los datos editables por el usuario no son roles.
4. Toda tabla expuesta debe tener RLS y políticas específicas por acción, propiedad y rol.
5. Toda actualización de filas debe impedir que el usuario cambie el propietario.
6. Las funciones privilegiadas deben minimizarse, revisar su `search_path`, validar identidad y limitar `EXECUTE`.
7. Mensajes, comentarios, reportes y chats necesitan moderación, bloqueo, denuncia y controles de privacidad antes de habilitarse.
8. No almacenar conversaciones, credenciales ni contenido privado en cachés compartidas del service worker.
9. No borrar ni alterar registros reales durante el desarrollo sin una migración revisada y un plan de recuperación.
10. Los contenidos publicados deben contar con autorización de distribución.

## 4. Orden de construcción

### Fase 0 — Base segura
- Documentar tablas, columnas, índices, buckets, políticas RLS, triggers y funciones actuales.
- Resolver la estrategia de identidad/roles sin depender de IDs secretos en frontend.
- Separar interfaz, servicios de datos, autenticación y componentes.
- Añadir pruebas de acceso para lector, creador, administrador y usuario no autenticado.
- Corregir PWA y caché sin cachear datos privados.

### Fase 1 — Núcleo de lectura
- Catálogo, búsqueda por título/género y últimos lanzamientos.
- Ficha de manga y lector móvil.
- Biblioteca real: guardar/quitar favoritos y continuar leyendo.
- Historial y preferencias del lector.

### Fase 2 — Herramientas de creador
- Perfil y página pública de creador.
- Solicitud de creador con flujo de revisión.
- Gestión segura de mangas, capítulos y páginas.
- Estadísticas básicas de lectura, sin exponer datos privados de lectores.

### Fase 3 — Comunidad segura
- Comentarios de manga/capítulo y comentarios vinculados a página.
- Reacciones, sugerencias de canon y votaciones.
- Puerta del Creador como canal formal y moderado.
- Reportes, bloqueo, límites anti-spam y panel de moderación.
- Mensajería directa solo después de definir controles de seguridad y privacidad.

### Fase 4 — Experiencia avanzada
- Temas oscuro/claro/sepia, ancho de página, gestos y zoom.
- Notificaciones y listas públicas.
- Caché de imágenes optimizada y modo sin conexión limitado a contenido autorizado.

### Fase 5 — Expansión
- Clubes, eventos, retos y funciones comunitarias.
- Monetización solo tras revisión legal, de edad, pagos, derechos de autor y protección del usuario.

## 5. Modelo conceptual (no ejecutar todavía)

Entidades propuestas, sujetas a comparación con el esquema real:

- `profiles`: perfil público y estado de cuenta.
- `user_roles`: asignaciones de rol controladas por servidor.
- `manga`: obra, descripción, portada, género, estado y propietario.
- `chapters`: capítulos ordenados por obra.
- `pages`: páginas ordenadas por capítulo y referencia de almacenamiento.
- `library_items`: favoritos/guardados por usuario.
- `reading_progress`: último capítulo/página por usuario y obra.
- `creator_requests`: solicitud, estado, revisores y marcas de tiempo.
- `comments`: comentarios de obra/capítulo/página con moderación.
- `reports`: denuncias y resolución.
- `canon_suggestions` y `canon_votes`: propuestas y votos con una regla de voto por usuario.
- `notifications`: avisos dirigidos al usuario.

No crear estas tablas hasta completar inventario y decidir migración compatible. No renombrar ni borrar las tablas V7 como parte de esta etapa.

## 6. Criterios de aceptación

- Un lector no puede publicar, editar ni eliminar contenido ajeno.
- Un creador solo administra sus propias obras y capítulos.
- Un creador no puede concederse a sí mismo un rol superior.
- Solo administradores autorizados revisan solicitudes y reportes.
- Un usuario no puede leer ni modificar la biblioteca, progreso o notificaciones de otro usuario.
- Los datos privados no se incluyen en cachés públicas.
- Las funciones principales se prueban en móvil y con sesión expirada.
- V7 sigue disponible en `main` hasta que V8LS supere revisión y pruebas.

## 7. Próximo trabajo técnico

1. Inventariar las definiciones reales de tablas, columnas, políticas, funciones y buckets de Supabase.
2. Crear una migración de desarrollo revisable; no aplicarla a producción.
3. Separar el frontend en módulos sin cambiar el comportamiento de V7 de golpe.
4. Añadir pruebas automatizadas para permisos y flujos críticos.
5. Abrir un Pull Request de V8LS para revisión antes de integrar.
