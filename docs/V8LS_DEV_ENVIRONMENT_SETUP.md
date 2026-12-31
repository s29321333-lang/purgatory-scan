# V8LS — Entorno de desarrollo aislado

## Estado verificado (2026-11-29)

- Proyecto Supabase visible: `Purgatory-scan` (`flntphsyqfntunjmitmg`).
- No aparece un segundo proyecto Supabase de desarrollo en la cuenta conectada.
- El proyecto visible se considera producción y queda fuera de las pruebas destructivas.
- No se han creado usuarios, tablas, políticas ni archivos de prueba en producción.

## Objetivo

Crear un proyecto Supabase independiente para validar el modelo V8LS, las políticas RLS, los roles y Storage sin afectar usuarios ni contenido real.

## Paso A — Crear el proyecto de desarrollo

1. Abrir el panel de Supabase: https://supabase.com/dashboard.
2. Crear un proyecto nuevo dentro de la organización adecuada.
3. Usar un nombre inequívoco, por ejemplo `Purgatory-scan-dev`.
4. Elegir una región cercana a la mayoría de usuarios previstos; documentar la elección.
5. Guardar la contraseña de base de datos en un gestor seguro. No incluirla en GitHub ni en el código del navegador.
6. Esperar a que el proyecto esté activo.
7. Conectar el proyecto de desarrollo a las herramientas de trabajo y confirmar su ID antes de ejecutar SQL.

## Paso B — Separar credenciales y datos

- Mantener el proyecto de producción y el de desarrollo completamente separados.
- Usar únicamente claves publishable/anon en clientes públicos.
- Nunca colocar claves `service_role`, secret keys o contraseñas en HTML, JavaScript público, repositorios o capturas.
- No copiar datos personales ni credenciales reales de usuarios a desarrollo.
- Usar cuentas ficticias de prueba, creadas expresamente en el proyecto de desarrollo.
- No reutilizar contraseñas de cuentas personales.

## Paso C — Preparar las identidades de prueba

Crear cinco cuentas ficticias, todas dentro del proyecto de desarrollo:

| Identidad | Rol esperado | Uso |
|---|---|---|
| lector_a | reader | Lectura y biblioteca propia |
| lector_b | reader | Verificar aislamiento entre lectores |
| creador_a | creator | Gestionar contenido propio |
| creador_b | creator | Verificar aislamiento entre creadores |
| admin_prueba | admin | Operaciones administrativas controladas |

Las asignaciones de rol deben hacerse mediante el mecanismo administrativo previsto, nunca editando metadatos de usuario desde el cliente.

## Paso D — Orden de pruebas

1. Confirmar que un visitante anónimo solo ve contenido publicado.
2. Confirmar que un lector no puede cambiar su propio rol.
3. Confirmar que lector_a no puede leer ni modificar datos privados de lector_b.
4. Confirmar que creador_a solo puede gestionar su propio contenido.
5. Confirmar que creador_a no puede modificar contenido de creador_b.
6. Confirmar que las operaciones administrativas fallan para usuarios no administradores.
7. Verificar rutas y permisos de Storage para portadas y páginas.
8. Ejecutar los asesores de seguridad y rendimiento.
9. Registrar resultados y errores antes de preparar cualquier migración.

## Criterios para empezar

- [ ] Proyecto de desarrollo creado y activo.
- [ ] ID del proyecto de desarrollo confirmado.
- [ ] Conexión de herramientas apuntando al proyecto correcto.
- [ ] Credenciales separadas y protegidas.
- [ ] Cuentas ficticias creadas en desarrollo.
- [ ] Matriz de pruebas revisada.
- [ ] Ninguna prueba destructiva ejecutada en producción.

## Límite de seguridad

Este documento no autoriza cambios en producción. No aplicar migraciones, cambiar RLS, alterar funciones ni cargar archivos hasta confirmar que la conexión activa corresponde al proyecto de desarrollo y revisar el SQL de prueba.

## Próximo paso después de crear el proyecto

Conectar el proyecto de desarrollo y verificar su ID con una consulta de solo lectura. Después preparar una migración inicial revisable y ejecutar las pruebas de la matriz RLS. La rama `main` seguirá intacta hasta una aprobación explícita.
