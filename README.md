# Chatwoot self-hosted con Docker (es-CL)

Stack mínimo y reproducible para correr **[Chatwoot](https://github.com/chatwoot/chatwoot)** self-hosted con Docker Compose: Postgres con `pgvector`, Redis, el servidor Rails y Sidekiq. Pensado para PYMEs y equipos que prefieren **ser dueños de sus datos** en vez de pagar por asiento en un SaaS cerrado.

> Mantenido por el equipo de **[n8n.cl](https://www.n8n.cl/)** y **[chatwoot.cl](https://chatwoot.cl/)** — operamos stacks open-source en producción para clientes en Chile y LATAM.

## Por qué self-hosted

- **Propiedad del dato**: las conversaciones viven en tu infraestructura, no en un tercero.
- **Sin costo por agente**: escalas agentes sin escalar la factura.
- **Multi-canal**: WhatsApp, web widget, email, Instagram, Telegram en una bandeja.

La guía paso a paso (incluyendo proxy + SSL y los errores típicos) está en:
👉 **[Cómo implementar Chatwoot self-hosted con Docker — chatwoot.cl](https://chatwoot.cl/implementar-chatwoot-self-hosted-docker-swarm/)**

## Requisitos

- Docker Engine 24+ y Docker Compose v2
- 2 vCPU / 4 GB RAM mínimo (recomendado 4 vCPU / 8 GB)
- Un dominio y un proxy con HTTPS por delante (Caddy, Nginx o Traefik)

## Uso rápido

```bash
git clone https://github.com/hectorsolis/chatwoot-selfhosted-docker.git
cd chatwoot-selfhosted-docker
./setup.sh          # genera .env con secretos, migra la BD y levanta los servicios
```

O manualmente:

```bash
cp .env.example .env          # completa FRONTEND_URL, SMTP y genera secretos
docker compose run --rm db-prepare
docker compose up -d
```

Genera secretos seguros:

```bash
openssl rand -hex 64   # SECRET_KEY_BASE
openssl rand -hex 16   # POSTGRES_PASSWORD / REDIS_PASSWORD
```

## Servicios

| Servicio     | Rol                                  |
|--------------|--------------------------------------|
| `postgres`   | Base de datos (pgvector pg16)        |
| `redis`      | Cache + cola de Sidekiq              |
| `db-prepare` | Migración inicial (corre y termina)  |
| `rails`      | Servidor web Chatwoot (puerto 3000)  |
| `sidekiq`    | Procesamiento de jobs en background  |

## Proxy + SSL

Chatwoot debe ir **detrás de un proxy con HTTPS**. Ejemplo mínimo con Caddy:

```caddyfile
chat.tudominio.cl {
    reverse_proxy localhost:3000
}
```

Asegúrate de que `FRONTEND_URL` en `.env` coincida exactamente con tu dominio y use `https://`.

## Actualizar

```bash
# cambia CHATWOOT_TAG en .env a la versión deseada, luego:
docker compose pull
docker compose run --rm db-prepare   # aplica migraciones de la nueva versión
docker compose up -d
```

## Relacionado

- 📄 [Implementar Chatwoot self-hosted con Docker (guía completa)](https://chatwoot.cl/implementar-chatwoot-self-hosted-docker-swarm/)
- 🔧 [Plantillas de workflows n8n para PYMEs](https://github.com/hectorsolis/n8n-cl-workflow-templates)
- 🤖 [n8n vs Claude Code Routines — comparación honesta](https://www.n8n.cl/en/n8n-vs-claude-code-routines/)

## Licencia

MIT. Chatwoot es marca de Chatwoot Inc.; este repo solo provee la orquestación Docker.
