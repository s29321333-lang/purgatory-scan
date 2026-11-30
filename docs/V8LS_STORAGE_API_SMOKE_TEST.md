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
7. Repite con `reader1.test@forge.local`: lectura privada y borrado cruzados deben quedar bloqueados. Para verificar que un lector no sube archivos, se requiere un caso de intento de subida con su propia identidad (la UI actual no ofrece un botón de carga directa para no crear registros sin dueño).
8. Entra como `admin.test@forge.local` y prueba lectura y borrado cruzados. El administrador debe poder gestionar archivos de borrador según las políticas actuales.

## Limitaciones de esta versión
- No ejecuta pruebas de Storage automáticamente en segundo plano: requiere inicio de sesión real en el navegador.
- No elimina automáticamente los mangas/archivos de prueba para evitar borrar recursos por accidente. Tras validar, se debe limpiar solo el archivo y manga identificados como temporales.
- No verifica todavía el acceso público a `manga-published`, ni límites MIME/tamaño. Son casos separados para la siguiente iteración.
- El SDK está fijado en `@supabase/supabase-js@2.119.2`.

## Criterios esperados
- Creador propietario: upload, download y upsert permitidos en su carpeta.
- Otro creador/lector: download/remove bloqueados en archivo privado ajeno.
- Administrador: acceso de gestión permitido por políticas.
