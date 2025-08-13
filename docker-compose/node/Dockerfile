# Usar Node.js 23 (misma versión que en local)
FROM node:23-alpine

# Establecer directorio de trabajo
WORKDIR /app

# Instalar herramientas básicas
RUN apk add --no-cache bash

# Instalar Ionic CLI globalmente
RUN npm install -g @ionic/cli

# Copiar scripts del proyecto
COPY scripts /var/www/cobro-facil-mobile/node

# Eliminar caracteres \r si vienen de Windows
RUN sed -i 's/\r$//' /var/www/cobro-facil-mobile/node/*.sh

# Otorgar permisos de ejecución a los scripts
RUN chmod +x /var/www/cobro-facil-mobile/node/*.sh

# Exponer el puerto 8100
EXPOSE 8100

# Comando por defecto
CMD ["/var/www/cobro-facil-mobile/node/run.sh"]