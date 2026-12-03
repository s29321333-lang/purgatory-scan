# V8LS — Lista de seguridad y salida

Esta lista es obligatoria antes de habilitar funciones o publicar cambios.

## Identidad y roles
- [ ] Identidad obtenida de la sesión verificada, no de un ID enviado por el navegador.
- [ ] Roles guardados en una fuente no editable por el usuario.
- [ ] Ninguna política de autorización depende de `user_metadata`.
- [ ] Un lector no puede actualizar su propio rol.
- [ ] Aprobación/revocación de creador ejecutada en operación controlada del servidor.
- [ ] Acceso de administrador probado con cuenta autorizada y cuenta normal.

## Base de datos y Storage
- [ ] RLS habilitado en todas las tablas de esquemas expuestos.
- [ ] Políticas SELECT/INSERT/UPDATE/DELETE revisadas por separado.
- [ ] UPDATE incluye comprobación de propietario tanto en USING como en WITH CHECK.
- [ ] Índices de columnas usadas por políticas y filtros revisados.
- [ ] Buckets privados/públicos decididos según derechos y modelo de publicación.
- [ ] Límites de tamaño y tipo MIME de imágenes configurados.
- [ ] No se expone una service-role/secret key.

## Comunidad
- [ ] Denunciar, bloquear y moderar antes de activar mensajes privados.
- [ ] Límites anti-spam y control de frecuencia.
- [ ] Reglas de privacidad y visibilidad claras.
- [ ] Controles adecuados para usuarios menores.
- [ ] Registro de acciones administrativas sin almacenar datos sensibles innecesarios.

## PWA y privacidad
- [ ] Service worker no cachea respuestas autenticadas ni endpoints privados.
- [ ] Caché versionada y limpieza segura de versiones antiguas.
- [ ] Funciona con red lenta, desconexión y sesión expirada.
- [ ] Los datos de cuenta se eliminan del estado local al cerrar sesión.

## Publicación
- [ ] Revisar diff completo y archivos incluidos.
- [ ] Ejecutar pruebas y revisar errores de consola.
- [ ] Revisar asesores de seguridad y rendimiento de Supabase.
- [ ] Verificar migración y plan de reversión.
- [ ] V7 permanece intacta hasta aprobación del PR.
