# Guía de Solución de Problemas - Laravel Docker

## Error: "Please provide a valid cache path"

### Descripción del Problema
Laravel requiere directorios específicos en `storage/framework/` para funcionar correctamente:
- `storage/framework/cache/` - Para archivos de caché
- `storage/framework/sessions/` - Para archivos de sesión
- `storage/framework/views/` - Para vistas compiladas

### Solución

#### 1. Crear directorios faltantes
```bash
mkdir -p cobro-facil-api/storage/framework/cache
mkdir -p cobro-facil-api/storage/framework/sessions
mkdir -p cobro-facil-api/storage/framework/views
```

#### 2. Configurar permisos
```bash
chmod -R 777 cobro-facil-api/storage
```

#### 3. Limpiar caché de Laravel
```bash
# Desde dentro del contenedor
php artisan config:clear
php artisan cache:clear
php artisan view:clear
php artisan route:clear
php artisan optimize:clear
```

#### 4. Reconstruir contenedores
```bash
docker-compose down
docker-compose build --no-cache
docker-compose up -d
```

### Prevención
Los directorios necesarios se crean automáticamente en:
- `docker-compose/php/Dockerfile` - Durante la construcción de la imagen
- `docker-compose/php/scripts/run.sh` - Durante la ejecución del contenedor

### Verificación
Para verificar que todo funciona correctamente:
1. Acceder a la aplicación en `http://localhost:8000`
2. Revisar los logs: `docker-compose logs api`
3. Verificar que no hay errores en `cobro-facil-api/storage/logs/laravel.log` 