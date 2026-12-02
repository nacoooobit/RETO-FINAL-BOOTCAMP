# Ficha de misión — Inmobiliaria

| Dato | Valor |
|---|---|
| Dominio | Inmobiliaria |
| Identificador (slug) | `inmobiliaria` |
| Base de datos | `inmobiliaria` |
| Usuario dueño de la base | `inmobiliaria_app` |
| Contraseña de la base | está en `compose.yaml` (misión 6: sácala de ahí) |
| Tu app a través del proxy | http://inmobiliaria.localhost:8541 |
| Marcador web | http://marcador.localhost:8541 |
| Registro de imágenes | `localhost:9541` |
| Rol de respaldo (misión 6) | `respaldo_inmobiliaria` |
| Repositorio restic (misión 6) | `respaldos/restic` (contraseña: `RESTIC_PASSWORD` en `.env`) |
| Rotación de logs (misión 8) | `max-size: 10m`, `max-file: 3` |
| Incidente del runbook (misión 8) | la app responde 503 en /api/health |
