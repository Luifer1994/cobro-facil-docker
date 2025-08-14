FROM php:8.4-fpm

# Establecer directorio de trabajo
WORKDIR /var/www/html

# Instalar dependencias del sistema
RUN apt-get update && apt-get install -y \
    git \
    curl \
    libpng-dev \
    libonig-dev \
    libxml2-dev \
    zip \
    unzip \
    libzip-dev \
    unixodbc-dev \
    libgssapi-krb5-2 \
    libssl-dev \
    gnupg \
    unixodbc \
    supervisor

# Instalar extensiones de PHP 
RUN docker-php-ext-install \
    pdo_mysql \
    mbstring \
    exif \
    pcntl \
    bcmath \
    gd \
    zip \
    sockets

# Limpiar cache de apt
RUN apt-get clean && rm -rf /var/lib/apt/lists/*

# Obtener el último Composer
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

# Copiar scripts del proyecto
COPY scripts /var/www/new-cobro-facil-api/php

# Configurar Supervisor con directorios y permisos adecuados
RUN mkdir -p /var/www/html/storage/logs/supervisor \
    && mkdir -p /var/www/html/storage/framework/cache \
    && mkdir -p /var/www/html/storage/framework/sessions \
    && mkdir -p /var/www/html/storage/framework/views \
    && touch /var/www/html/storage/logs/supervisor/supervisord.log \
    && chown -R www-data:www-data /var/www/html/storage \
    && chmod -R 777 /var/www/html/storage

# Copiar configuración de supervisor
COPY supervisor /etc/supervisor/conf.d

# Configurar supervisor para usar un directorio personalizado de logs
RUN echo "[supervisord]\nlogfile=/var/www/html/storage/logs/supervisor/supervisord.log\nlogfile_maxbytes=50MB\nlogfile_backups=10\nloglevel=info\npidfile=/var/www/html/supervisord.pid\nnodaemon=false\n" > /etc/supervisor/supervisord.conf

# Eliminar caracteres \r si vienen de Windows
RUN sed -i 's/\r$//' /var/www/new-cobro-facil-api/php/*.sh

# Otorgar permisos de ejecución a los scripts
RUN chmod +x /var/www/new-cobro-facil-api/php/*.sh

# Configurar límites de subida
RUN echo "upload_max_filesize = 100M" >> /usr/local/etc/php/php.ini && \
    echo "post_max_size = 100M" >> /usr/local/etc/php/php.ini

# Comando por defecto
CMD ["/var/www/new-cobro-facil-api/php/run.sh"]