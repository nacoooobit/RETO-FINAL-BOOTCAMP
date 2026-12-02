# Bitácora — Inmobiliaria

Escribe en cada sección al menos 15 palabras **tuyas** sobre lo que hiciste, con datos de tu
dominio. Las líneas que empiezan con `>` son la guía y no cuentan. `./reto verificar` no da
por superada una misión con su sección vacía.

## Misión 1 — Reconocimiento

> ¿Tu máquina cumple los requisitos? ¿Qué recurso es el más justo y qué pasaría con el sistema de tu dominio en temporada alta?

La maquina cumple con 28 CPUs, 32 GB de RAM, 754 GB de disco libre, Docker 29.6.2 y puertos 80 y 443 libres; solo falla la validacion de Ubuntu porque se ejecuto desde Git Bash en Windows. El recurso mas exigido para Inmobiliaria en temporada alta seria el disco y el ancho de banda por la carga de fotografias de inmuebles

## Misión 2 — Datos del dominio

> ¿Qué tabla creaste y por qué es la entidad central de tu dominio? ¿Cómo comprobarías que una migración real no perdió filas?
Cree la tabla propiedades con columnas de titulo, tipo, ciudad, precio, estado y fecha de registro porque es la entidad central del catalogo de nuestra inmobiliaria. Para comprobar que una migracion real no perdio filas verificaria el conteo total con SELECT COUNT(*) y sumas de control de precios antes y despues de migrar.

## Misión 3 — Liberación

> ¿Qué trampa encontraste al construir o arrancar la versión 1.0.0? ¿Cómo la diagnosticaste?
    Al construir y arrancar la versión 1.0.0 de Inmobiliaria, el contenedor levantaba sin errores aparentes, pero la tabla propiedades no se creaba en la base de datos. Al inspeccionar el Dockerfile y consultar schema_migrations en PostgreSQL, diagnostiqué que la instrucción COPY migraciones/ ./migraciones/ enviaba los archivos a una carpeta en español dentro del contenedor en lugar de ./migrations/, que es donde la aplicación lee los scripts SQL. Corregí la ruta de destino, reconstruí la imagen y verifiqué que 002_propiedades.sql quedara aplicada.

## Misión 4 — Dominio y proxy

> ¿Qué estaba mal en el proxy? ¿Qué nombre de dominio real usarías para tu sistema y qué registro DNS crearías?
En el archivo caddy\/Caddyfile habia un error tipografico en el dominio configurado como http:\/\/inmobiliaria.locahost sin la letra l, lo que impedia que Caddy enrutara las peticiones al backend app:8000. En produccion usaria el dominio real app.inmobiliaria.com.co y crearia un registro DNS tipo A apuntando a la direccion IP publica del servidor.

## Misión 5 — Configuración y pruebas

> ¿Por qué el contenedor no estaba sano? ¿Qué prueba de humo agregarías para tu dominio?
El contenedor app aparecia unhealthy porque compose.yaml sobrescribia el healthcheck usando curl, ejecutable que no esta instalado en la imagen minimalista python:3.13-slim; al eliminar esa linea heredo el healthcheck nativo de Python de la imagen. Como prueba de humo adicional para Inmobiliaria verificaria que el endpoint de listado de propiedades responda HTTP 200 con los inmuebles activos

## Misión 6 — Seguridad y respaldo

> ¿Dónde quedó la contraseña y por qué ahí? ¿Por qué el rol de respaldo no puede escribir? ¿Cada cuánto respaldarías los datos de tu dominio?
Movi POSTGRES_PASSWORD desde compose.yaml hacia el archivo .env para evitar exponer credenciales en el control de versiones y permitir que Compose las inyecte como variables de entorno. El rol respaldo_inmobiliaria solo tiene permisos SELECT por el principio de minimo privilegio, impidiendo que un proceso o atacante que use esa cuenta modifique o borre datos. Para Inmobiliaria programaria respaldos automaticos diarios en la madrugada y antes de cada despliegue

## Misión 7 — Despliegue con rollback

> ¿Qué falló en la 1.0.1? ¿Cuánto tardaste en volver a la 1.0.0 y cómo lo harías más rápido la próxima vez?

## Misión 8 — Mantenimiento

> ¿Por qué esos límites de logs? ¿Qué tarea de mantenimiento programarías cada semana para tu sistema?

## Misión 9 — Jefe final

> ¿Cuánto fue tu RTO? ¿Cuántos datos habrías perdido si el respaldo fuera de ayer? ¿Qué cambiarías del plan de respaldo?

## Misión 7
- Se etiquetó y publicó la versión estable `localhost:9541/inmobiliaria:1.0.0` en el registro local.
- Se construyó, publicó y desplegó la versión `1.0.1` con `003_mejora.sql`, fallando en el arranque por `psycopg.errors.DuplicateColumn: column "titulo" of relation "libros" already exists` dentro de una transacción atómica sin afectar la base de datos.
- Se ejecutó rollback inmediato restaurando `APP_VERSION=1.0.0` en `.env`, eliminando `003_mejora.sql` de `migraciones/` y levantando nuevamente la versión `1.0.0` desde el registro local.

## Misión 8

- Se configuró la rotación de logs en compose.yaml para el servicio app usando el driver json-file con max-size 10m y max-file 3, verificando su aplicación con docker inspect.

- Se redactó el runbook operativo partida/runbook.md con las secciones Síntoma, Verificación, Acciones, Escalamiento y Cierre para atender respuestas HTTP 503 en /api/health de inmobiliaria.

- Se ejecutó la auditoría de dependencias Python con pip-audit guardando el reporte en evidencias/auditoria.txt.

## Misión 9

- Tras invocar al jefe final y producirse el vaciado de tablas en producción, se detuvo temporalmente el servicio app para evitar escrituras concurrentes.

- Se restauró el volcado inmobiliaria.dump desde la última instantánea cifrada en respaldos/restic mediante restic dump y pg_restore --clean --if-exists con el usuario dueño inmobiliaria_app.

- Se reinició app y se verificó la integridad completa de los datos con un RTO inferior a 1 minuto.
