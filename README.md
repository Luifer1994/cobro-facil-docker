# Cobro Fácil

Cuatro repos. Arrancan del [esqueleto](https://github.com/Luifer1994/skeleton-docker), con la misma arquitectura de Blyfast:

- [cobro-facil-api](https://github.com/Luifer1994/cobro-facil-api): Laravel y PostgreSQL, una base por negocio, JWT y permisos.
- [cobro-facil-app](https://github.com/Luifer1994/cobro-facil-app): Vue 3, PrimeVue, TanStack Query, Zod y Capacitor.
- [cobro-facil-landing](https://github.com/Luifer1994/cobro-facil-landing): la página pública, en Astro.
- Este repo levanta Postgres, la API, la app y la landing.

Todo es solo en español y en tema claro por defecto.

## Arranque

Los repos van uno al lado del otro; el compose los monta desde `../` (`DIR_API`, `DIR_APP` y `DIR_LANDING` en `.env`).

```bash
mkdir COBRO-FACIL && cd COBRO-FACIL
git clone https://github.com/Luifer1994/cobro-facil-api.git
git clone https://github.com/Luifer1994/cobro-facil-app.git
git clone https://github.com/Luifer1994/cobro-facil-landing.git
git clone https://github.com/Luifer1994/cobro-facil-docker.git
cd cobro-facil-docker
cp .env.example .env
docker compose up -d --build
```

- API: http://localhost:8010
- App: http://localhost:3012
- Landing: http://localhost:4012

Los puertos son distintos a los del esqueleto (8000 y 3002) para que puedan correr a la vez. Se cambian en `.env`.

El primer arranque migra y siembra dos accesos (contraseña `password`):

| Correo | Dónde entra |
|---|---|
| `admin@cobrofacil.test` | Panel de la plataforma (tú, el dueño): registra y suspende negocios |
| `demo@cobrofacil.test` | Negocio Demo, con usuarios y roles |

No hay registro público. Cada negocio lo registra el dueño de la plataforma en "Negocios" con su nombre, documento (NIT, CC o CE), celular y correo; ese correo es también el acceso de su administrador. Se crea su base de datos y ese acceso. También se puede por consola: `docker exec cobro_facil_api php artisan tenant:create "Nombre" correo@dominio.com clave`.

## Qué trae

La base del esqueleto: módulos, un `execute()` por service, login, permisos y la capa móvil (safe area, splash, status bar, botón atrás, archivos y live update, apagado hasta poner `VITE_CAPAWESOME_APP_ID`).

La lógica de cobros todavía no existe. Un módulo nuevo es una carpeta en `app/Http/Modules` y otra en `src/modules`, cada una con su archivo de rutas.

Reglas, las mismas de Blyfast: [docs/ARQUITECTURA_BACKEND.md](docs/ARQUITECTURA_BACKEND.md) y [docs/ARQUITECTURA_FRONTEND.md](docs/ARQUITECTURA_FRONTEND.md). Se comprueban solas:

- App: `npm run lint:arch`. El dev server muestra el error en pantalla y el build falla.
- API: `docker exec cobro_facil_api php vendor/bin/phpunit --testsuite=Architecture`.

## Producción (VPS Hostinger + Cloudflare)

| Dominio | Qué | Contenedor (127.0.0.1) |
|---|---|---|
| `cobrofacil.co` | Página pública (cobro-facil-landing) | `landing` → 8087 |
| `app.cobrofacil.co` | App web (cobro-facil-app) | `app` → 8085 |
| `api.cobrofacil.co` | API + tiempo real `/app` (cobro-facil-api) | `api-nginx` → 8086 |

El VPS es compartido (Vive Plato usa 8081-8082, Voy Pa Esa 8083-8084): su Nginx es el único que escucha 80/443, con
el certificado de origen de Cloudflare (15 años) y Cloudflare en modo **Full (strict)**.

**Cómo llega un cambio:** push a `main` en api, app o landing → GitHub Actions prueba, construye la imagen, la publica en
`ghcr.io` y por SSH hace `pull` + `up` en `/var/www/cobrofacil` (el API además migra la base central y la de cada negocio,
sincroniza permisos y el usuario root). Un push a este repo vuelve a levantar todo con el compose nuevo.

**Una sola vez en el VPS:**

```bash
git clone https://github.com/Luifer1994/cobro-facil-docker.git /var/www/cobrofacil
cd /var/www/cobrofacil && cp .env.prod.example .env && chmod 600 .env   # llenar secretos
mkdir -p secrets && chmod 700 secrets                                    # secrets/firebase.json (push)
# Certificado: /etc/nginx/ssl/cobrofacil/cloudflare-origin.{pem,key} (la llave se genera en el VPS)
cp prod/host-nginx/cobrofacil.conf /etc/nginx/sites-available/cobrofacil
ln -s /etc/nginx/sites-available/cobrofacil /etc/nginx/sites-enabled/cobrofacil
nginx -t && systemctl reload nginx
docker compose -f docker-compose.prod.yml up -d
docker compose -f docker-compose.prod.yml exec -T api php artisan migrate --force
docker compose -f docker-compose.prod.yml exec -T api php artisan db:seed --force   # acceso central y root
```

**GitHub (en api, app, landing y este repo):** secretos `VPS_HOST`, `VPS_USER`, `VPS_SSH_KEY` (y `GHCR_TOKEN` opcional) y
variable `ENABLE_VPS_DEPLOY=true`. En cobro-facil-app además la variable `REVERB_APP_KEY` (la misma del `.env` del VPS).
