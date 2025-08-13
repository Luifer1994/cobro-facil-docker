#!/usr/bin/env bash

echo ".:COBRO-FACIL-MOBILE:."
echo "-------------"
echo ">> Ambiente de Desarrollo Frontend (Ionic Vue)."

NODE_MODULES_DIR="node_modules"
WORKDIR="/app"

cd "$WORKDIR"

# Verificar si existe package.json
if [ -f "package.json" ]; then
  echo " > package.json encontrado."
  
  if [ -d "$NODE_MODULES_DIR" ]; then
    echo " > Optimizando aplicación."
    # Solo limpiar caché si es necesario
    npm run build --if-present > /dev/null 2>&1 || true
  else
    # Solo instalar si no existe node_modules
    PACKAGE_LOCK="package-lock.json"
    if [ -f "$PACKAGE_LOCK" ]; then
      echo " > package-lock.json encontrado. Eliminando para evitar problemas de instalación."
      rm package-lock.json
    fi
    
    echo " > Instalando dependencias de npm..."
    npm install
    
    echo " > Dependencias instaladas correctamente."
  fi
else
  echo " > ERROR: package.json no encontrado en /app"
  ls -la /app
  exit 1
fi

echo ">> Ambiente Iniciado Correctamente."
echo " > Iniciando servidor de desarrollo..."

# Iniciar Ionic serve
exec ionic serve --host=0.0.0.0 --port=8100 --no-open