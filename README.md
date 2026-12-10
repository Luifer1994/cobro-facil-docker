# Cobro Fácil

Tres repos. Arrancan del [esqueleto](https://github.com/Luifer1994/skeleton-docker), con la misma arquitectura de Blyfast:

- [cobro-facil-api](https://github.com/Luifer1994/cobro-facil-api): Laravel y PostgreSQL, una base por negocio, JWT y permisos.
- [cobro-facil-app](https://github.com/Luifer1994/cobro-facil-app): Vue 3, PrimeVue, TanStack Query, Zod y Capacitor.
- Este repo levanta Postgres, la API y la app.

## Arranque

Los tres repos van uno al lado del otro; el compose monta la API y la app desde `../` (`DIR_API` y `DIR_APP` en `.env`).

```bash
mkdir COBRO-FACIL && cd COBRO-FACIL
git clone https://github.com/Luifer1994/cobro-facil-api.git
git clone https://github.com/Luifer1994/cobro-facil-app.git
git clone https://github.com/Luifer1994/cobro-facil-docker.git
cd cobro-facil-docker
cp .env.example .env
docker compose up -d --build
```

- API: http://localhost:8010
- App: http://localhost:3012

Los puertos son distintos a los del esqueleto (8000 y 3002) para que puedan correr a la vez. Se cambian en `.env`.

El primer arranque migra y siembra dos accesos (contraseña `password`):

| Correo | Dónde entra |
|---|---|
| `demo@cobrofacil.test` | Negocio Demo, con usuarios y roles |
| `admin@cobrofacil.test` | Panel central, sin negocio |

No hay registro público. Otro negocio: `php artisan tenant:create "Nombre" correo@dominio.com clave`.

## Qué trae

La base del esqueleto: módulos, un `execute()` por service, login, permisos y la capa móvil (safe area, splash, status bar, botón atrás, archivos y live update, apagado hasta poner `VITE_CAPAWESOME_APP_ID`).

La lógica de cobros todavía no existe. Un módulo nuevo es una carpeta en `app/Http/Modules` y otra en `src/modules`, cada una con su archivo de rutas.

Reglas, las mismas de Blyfast: [docs/ARQUITECTURA_BACKEND.md](docs/ARQUITECTURA_BACKEND.md) y [docs/ARQUITECTURA_FRONTEND.md](docs/ARQUITECTURA_FRONTEND.md). Se comprueban solas:

- App: `npm run lint:arch`. El dev server muestra el error en pantalla y el build falla.
- API: `docker exec cobro_facil_api php vendor/bin/phpunit --testsuite=Architecture`.
