# V8LS — Storage API smoke test

Herramienta temporal: `tools/storage-smoke-test.html`.

## Entorno y seguridad
- Apunta exclusivamente a `Purgatory-scan-dev` (`nulzkiyleggrdjhgynnb`).
- Usa la publishable key del proyecto DEV, nunca una service-role/secret key.
- Las cuentas `creator1.test@forge.local`, `creator2.test@forge.local`, `reader1.test@forge.local`, `reader2.test@forge.local` y `admin.test@forge.local` son cuentas de prueba.
- No incluir contraseñas en el repositorio ni en capturas.
- La herramienta no escribe en producción y no modifica `main`.

## Ejecución manual
1. Descarga el HTML desde la rama `v8ls` y ábrelo en un navegador moderno (no dentro de un visor de texto).
2. Conecta con el proyecto DEV y entra como `creator1.test@forge.local`.
3. Pulsa **Crear manga y subir imagen privada**. Debe crear un manga temporal y subir un PNG a `manga-drafts/{creator1_uid}/{manga_id}/storage-smoke.png`.
4. Ejecuta **Probar descarga propia** y **Probar reemplazo (upsert)**; ambos deben pasar.
5. Copia la ruta. Cierra sesión.
6. Entra como `creator2.test@forge.local` y ejecuta **lectura cruzada** y **borrado cruzado** con la ruta de creator1. Ambos deben quedar bloqueados.
7. Repite con `reader1.test@forge.local`: lectura privada, borrado cruzado y subida a carpeta ajena deben quedar bloqueados.
8. Entra como `admin.test@forge.local` y prueba lectura cruzada. El administrador debe poder leer y gestionar archivos de borrador según las políticas actuales.
9. Vuelve a entrar como creator1 y usa **Limpiar mi manga y archivo de prueba** para borrar únicamente el PNG y manga temporales creados por la herramienta.

## Pruebas del bucket publicado\n1. Inicia sesión como `admin1.test@forge.local` y pulsa **Crear PNG publicado (solo admin)**. Esto crea un archivo PNG temporal bajo `forge-storage-probe/` en `manga-published`.\n2. Pulsa **Probar descarga pública sin sesión**. Debe responder HTTP 200; la petición se hace sin sesión ni clave.\n3. Cierra sesión e inicia como `creator1.test@forge.local`; pulsa **Probar subida como creador (debe fallar)**. Debe mostrar denegación.\n4. Vuelve a iniciar como `admin1.test@forge.local`; pulsa **Probar reemplazo como admin** y luego **Borrar PNG temporal publicado**.\n5. No ejecutes las pruebas sobre rutas de mangas reales.\n\n## Limitaciones de esta versión
- No ejecuta pruebas de Storage automáticamente en segundo plano: requiere inicio de sesión real en el navegador.
- La limpieza manual elimina únicamente el objeto y manga creados por el botón de prueba en la sesión actual. No uses esa acción en cuentas o recursos reales.
- Verifica descarga pública sin sesión, subida denegada para creador y upsert/limpieza del archivo temporal para administrador. Los límites MIME/tamaño quedan pendientes.
- El SDK está fijado en `@supabase/supabase-js@2.119.2`.

## Criterios esperados
- Creador propietario: upload, download y upsert permitidos en su carpeta.
- Otro creador/lector: download/remove bloqueados en archivo privado ajeno.
- Administrador: acceso de gestión permitido por políticas. La herramienta reconoce las cuentas de prueba `admin.test@forge.local` y `admin1.test@forge.local` para etiquetar resultados; esto es solo una etiqueta de diagnóstico, no una comprobación de autorización. La base de datos sigue aplicando RLS.
- **Borrado cruzado es destructivo**: ejecutarlo como administrador elimina el objeto indicado. No se necesita para validar lectura; úsalo solo con archivos temporales.
