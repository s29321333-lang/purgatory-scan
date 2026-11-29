# V8LS — Matriz RLS y plan de pruebas

> Estado: diseño técnico, no ejecutable. No aplicar directamente a Supabase de producción.
> Alcance: primera versión de V8LS (perfiles, roles, mangas, capítulos, páginas, biblioteca, progreso y solicitudes de creador).

## 1. Identidades de prueba

Crear cuentas independientes en un proyecto de desarrollo:
- ANON: visitante sin sesión.
- L1: lector autenticado.
- CA: creador A.
- CB: creador B.
- ADM: administrador asignado por procedimiento seguro.

No reutilizar cuentas reales ni elevar cuentas personales en producción para estas pruebas.

## 2. Matriz de permisos esperada

| Recurso | ANON | L1 | CA | CB | ADM |
|---|---|---|---|---|---|
| Perfiles públicos | Solo campos públicos | Solo campos públicos | Solo campos públicos | Solo campos públicos | Según necesidad de moderación |
| Editar perfil propio | No | Sí, campos permitidos | Sí, campos permitidos | Sí, campos permitidos | Sí, campos permitidos |
| Leer rol interno | No | No | No | No | Solo por función administrativa |
| Cambiar su propio rol | No | No | No | No | Solo operación auditada |
| Ver mangas publicados | Sí | Sí | Sí | Sí | Sí |
| Ver borradores propios | No | No | Sí, solo CA | Sí, solo CB | Sí, por moderación |
| Ver borradores ajenos | No | No | No | No | Sí, por moderación |
| Crear manga | No | No | Sí | Sí | Sí |
| Editar/eliminar manga | No | No | Solo CA | Solo CB | Sí, auditado |
| Gestionar capítulos/páginas | No | No | Solo mangas CA | Solo mangas CB | Sí, auditado |
| Biblioteca propia | No | Sí | Sí | Sí | Solo su propia cuenta |
| Biblioteca ajena | No | No | No | No | No por defecto |
| Progreso propio | No | Sí | Sí | Sí | Solo su propia cuenta |
| Progreso ajeno | No | No | No | No | No por defecto |
| Crear solicitud de creador | No | Sí | Flujo definido | Flujo definido | No |
| Leer solicitud propia | No | Sí | Sí | Sí | Sí |
| Revisar solicitudes ajenas | No | No | No | No | Sí |
| Aprobar/rechazar solicitud | No | No | No | No | Sí, con registro |

## 3. Reglas de diseño RLS

### Perfiles
- El usuario autenticado puede actualizar únicamente su propia fila.
- La política de actualización valida propiedad tanto en USING como en WITH CHECK.
- Columnas como user_id, roles, estado de moderación y marcas administrativas no son editables por el usuario.
- Separar datos públicos del perfil y datos privados si fuera necesario.

### Roles
- Tabla en un esquema no expuesto por la Data API, por ejemplo private.
- Sin permisos directos de INSERT/UPDATE/DELETE para anon ni authenticated.
- No basar autorización en raw_user_meta_data, user_metadata ni valores enviados desde el navegador.
- Concesión/revocación solo mediante flujo administrativo verificado y auditable.
- Funciones privilegiadas con search_path seguro, referencias calificadas y EXECUTE limitado; evitar SECURITY DEFINER en esquemas expuestos.

### Mangas, capítulos y páginas
- SELECT público solo si el manga y el capítulo están publicados.
- Un creador gestiona solo contenido cuyo propietario coincide con auth.uid() y cuyo rol vigente sea creator.
- La autorización de páginas comprueba la cadena página → capítulo → manga → creador.
- Un usuario no puede cambiar creator_id, estados privilegiados ni publicar contenido ajeno.
- Para UPDATE, validar fila original y nuevo valor mediante USING y WITH CHECK.

### Biblioteca y progreso
- SELECT/INSERT/UPDATE/DELETE limitados a user_id = auth.uid().
- Para progreso, verificar además que el capítulo sea visible para ese usuario.
- La identidad procede de la sesión, no de un user_id enviado por el formulario.

### Solicitudes de creador
- INSERT solo para el usuario autenticado, con estado inicial pending.
- El solicitante puede leer su solicitud, pero no cambiar estado ni revisor.
- Solo un administrador puede revisar; el cambio de rol debe ocurrir en la misma operación transaccional y quedar registrado.

### Storage
- Separar objetos publicados de cargas privadas/borradores.
- Un bucket público solo contiene archivos aprobados para publicación.
- Las cargas privadas usan bucket privado y políticas que validan propietario, rol y ruta.
- Limitar tipos MIME y tamaño; verificar que la extensión coincida con el tipo real.
- Evitar que cambiar nombre/ruta permita sobrescribir archivos de otra cuenta.
- Publicar debe ser una acción explícita y autorizada, no consecuencia de subir un archivo.

## 4. Casos de prueba obligatorios

### Escalada de privilegios
1. L1 intenta cambiar su rol a creator: debe fallar.
2. CA intenta cambiar su rol a admin: debe fallar.
3. CA intenta insertar una fila en la tabla privada de roles: debe fallar.
4. L1 modifica user_metadata para declararse administrador: sus permisos no cambian.
5. ADM aprueba una solicitud válida: solo entonces se concede creator.
6. L1 invoca directamente la función de aprobación: debe fallar.

### Aislamiento entre creadores
1. CA crea un manga en borrador: CA puede verlo; CB y ANON no.
2. CB intenta editar el manga de CA: denegación o cero filas afectadas.
3. CB intenta insertar capítulo en manga de CA: debe fallar.
4. CB intenta cambiar el propietario de un manga a su UUID: debe fallar.
5. CB intenta cargar o borrar objetos bajo la ruta de CA: debe fallar.

### Publicación
1. ANON puede leer manga, capítulos y páginas publicados.
2. ANON no puede leer borradores ni capítulos de manga no publicado.
3. Un capítulo publicado dentro de manga no publicado sigue siendo inaccesible.
4. Una página no publicada no debe ser accesible mediante URL pública.
5. Publicar requiere permiso de propietario y rol válido.

### Privacidad de usuario
1. L1 puede consultar su biblioteca y progreso.
2. L1 no puede consultar ni modificar biblioteca o progreso ajenos.
3. Enviar un user_id ajeno en INSERT/UPDATE debe fallar.
4. ADM no obtiene automáticamente permiso para consultar el progreso privado de todos.

### Solicitudes
1. L1 puede crear una solicitud pendiente propia.
2. L1 no puede crear una solicitud para otra cuenta.
3. L1 no puede cambiar status, reviewed_by ni reviewed_at.
4. L1 no puede leer solicitudes de otros usuarios.
5. ADM puede aprobar/rechazar y queda registro del actor y fecha.

### Storage
1. ANON solo accede a medios publicados en bucket público.
2. L1 no puede listar ni descargar borradores privados de CA.
3. CA puede cargar solo en su propia ruta.
4. CA no puede sobrescribir ni eliminar archivos de CB.
5. MIME no permitido o tamaño superior al límite se rechaza.

## 5. Evidencia y criterios de aprobación

Para cada caso guardar identidad/rol, operación, resultado esperado/real, error devuelto sin tokens ni secretos y evidencia de que no se modificó información ajena.

Aprobación requiere:
- Todos los casos de denegación pasan.
- Todas las operaciones permitidas funcionan.
- Pruebas con sesiones reales distintas, no solo SQL ejecutado como postgres.
- Revisión de políticas permisivas duplicadas (OR entre políticas) y advisors.
- Revisión de Storage por separado de las tablas.
- Sin cambios en V7 hasta completar pruebas y plan de reversión.

## 6. Orden de trabajo
1. Levantar un proyecto Supabase de desarrollo aislado.
2. Implementar el esquema V8LS de prueba.
3. Aplicar políticas mínimas por tabla.
4. Ejecutar la matriz con cinco identidades.
5. Revisar advisors y logs.
6. Corregir y repetir pruebas.
7. Solo después preparar una migración revisable y un plan de respaldo/rollback.

**Prohibido en esta etapa:** aplicar políticas, modificar buckets, tocar usuarios/roles reales o migrar contenido en producción.