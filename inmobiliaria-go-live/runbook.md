# Runbook Operativo — Inmobiliaria (inmobiliaria)
**Incidente:** La aplicación responde HTTP 503 Service Unavailable en /api/health.

## Síntoma
El endpoint de monitoreo http://inmobiliaria.localhost:8541/api/health devuelve código de estado 503 Service Unavailable o falla el healthcheck del contenedor reto-inmobiliaria-app-1. Los usuarios del portal inmobiliaria experimentan errores al consultar el catálogo de propiedades porque la aplicación no logra comunicarse con la base de datos PostgreSQL (inmobiliaria) o el proceso interno del servidor web quedó bloqueado.

## Verificación
1. Comprobar el estado de los contenedores y sus healthchecks desde partida/ ejecutando docker compose ps.
2. Verificar directamente la respuesta de salud de la aplicación a través del proxy Caddy con curl -i --resolve inmobiliaria.localhost:8541:127.0.0.1 http://inmobiliaria.localhost:8541/api/health y revisar los registros recientes con docker compose logs --tail=50 app db.
3. Confirmar disponibilidad de PostgreSQL (reto-inmobiliaria-db-1) con pg_isready -U inmobiliaria_app -d inmobiliaria y espacio en disco disponible con df -h.

## Acciones
1. Si db está caída o unhealthy: Levantar o reiniciar primero el servicio de base de datos y esperar estado saludable con docker compose up -d --wait db.
2. Si db está saludable pero app sigue devolviendo 503: Reiniciar el servicio app de inmobiliaria para restablecer el pool de conexiones hacia PostgreSQL mediante docker compose restart app.
3. Si tras un despliegue reciente app no arranca por una migración fallida: Ejecutar rollback inmediato ajustando APP_VERSION=1.0.0 en .env y redesplegando desde el registro localhost:9541/inmobiliaria:1.0.0 con docker compose up -d --wait app.

## Escalamiento
- Nivel 1 (Guardia de Operaciones / SRE): Ejecuta las verificaciones y reinicios controlados en un tiempo máximo de 10 minutos.
- Nivel 2 (Administrador de Bases de Datos / Infraestructura): Escalar si reto-inmobiliaria-db-1 presenta corrupción de datos, disco lleno o fallos persistentes de autenticación para inmobiliaria_app (evaluar restauración desde el snapshot de respaldos/restic).
- Nivel 3 (Equipo de Desarrollo Backend): Escalar si el código HTTP 503 persiste con base de datos saludable tras hacer rollback a 1.0.0.

## Cierre
1. Confirmar que curl -s --resolve inmobiliaria.localhost:8541:127.0.0.1 http://inmobiliaria.localhost:8541/api/health responde 200 OK y que /api/propiedades opera con normalidad.
2. Verificar que docker compose ps muestre db, app y proxy activos (Up / healthy).
3. Registrar la hora de inicio, causa raíz, acciones aplicadas y hora de resolución en bitacora.md.
