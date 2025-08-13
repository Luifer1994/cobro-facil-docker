# Guía de Servicios - Interfaces Flexibles

## Descripción General

Se han mejorado las interfaces de servicios para hacerlas más flexibles y reutilizables. Ahora los servicios pueden recibir diferentes tipos de parámetros y manejar validaciones de forma consistente.

## Interfaces Disponibles

### 1. ServiceInterface (Básica)
```php
interface ServiceInterface
{
    public function execute(mixed $params = null, array $options = []): Result;
}
```

**Características:**
- Parámetros flexibles (array, objeto, string, int, float, null)
- Opciones adicionales como array separado
- Retorna siempre un objeto `Result`

### 2. ValidatableServiceInterface (Con Validación)
```php
interface ValidatableServiceInterface extends ServiceInterface
{
    public function validate(mixed $params): Result;
    public function getValidationRules(): array;
}
```

**Características:**
- Extiende `ServiceInterface`
- Incluye validación automática de parámetros
- Usa reglas de validación de Laravel

## Clase Base Mejorada

### BaseService
Proporciona métodos útiles para todos los servicios:

#### Métodos Principales:
- `normalizeParams(mixed $params): array` - Convierte cualquier tipo a array
- `getParam(mixed $params, string $key, mixed $default = null)` - Extrae un valor específico
- `validateParams(mixed $params, array $rules): Result` - Valida parámetros
- `executeOperation(callable $operation, string $successMessage, string $errorMessage): Result` - Ejecuta con manejo de errores

## Ejemplos de Uso

### 1. Servicio Simple (Sin Validación)

```php
class GetAllCategoryService extends BaseService implements ServiceInterface
{
    public function execute(mixed $params = null, array $options = []): Result
    {
        return $this->executeOperation(function () use ($params) {
            // Extraer parámetros
            $includeInactive = $this->getParam($params, 'include_inactive', false);
            $limit = $this->getParam($params, 'limit', null);
            $search = $this->getParam($params, 'search', '');
            
            // Lógica del servicio...
            return $data;
        }, self::MESSAGE_GETS_SUCCESS, self::MESSAGE_GETS_FAILURE);
    }
}
```

### 2. Servicio con Validación

```php
class CreateCategoryService extends BaseService implements ValidatableServiceInterface
{
    public function execute(mixed $params = null, array $options = []): Result
    {
        // Validar primero
        $validation = $this->validate($params);
        if (!$validation->isSuccess()) {
            return $validation;
        }

        return $this->executeOperation(function () use ($params) {
            $normalized = $this->normalizeParams($params);
            // Lógica del servicio...
            return $result;
        }, self::MESSAGE_CREATED_SUCCESS, self::MESSAGE_CREATED_FAILURE);
    }

    public function validate(mixed $params): Result
    {
        return $this->validateParams($params, $this->getValidationRules());
    }

    public function getValidationRules(): array
    {
        return [
            'name' => 'required|string|max:255',
            'icon' => 'nullable|string|max:100',
            'active' => 'boolean',
        ];
    }
}
```

## Diferentes Formas de Llamar Servicios

### 1. Con Array
```php
$service = new GetAllCategoryService();
$result = $service->execute([
    'include_inactive' => true,
    'limit' => 5,
    'search' => 'pizza'
]);
```

### 2. Con String (ID)
```php
$service = new GetCategoryByIdService();
$result = $service->execute('hamburguesas');
```

### 3. Con Número
```php
$service = new GetCategoryByIdService();
$result = $service->execute(1);
```

### 4. Con Objeto
```php
$service = new CreateCategoryService();
$result = $service->execute((object)[
    'name' => 'Nueva Categoría',
    'icon' => 'starOutline'
]);
```

### 5. Con Opciones Adicionales
```php
$service = new GetAllCategoryService();
$result = $service->execute(
    ['search' => 'pizza'],
    ['cache' => true, 'timeout' => 30]
);
```

## Ventajas de la Nueva Implementación

1. **Flexibilidad**: Acepta cualquier tipo de parámetro
2. **Consistencia**: Todos los servicios retornan `Result`
3. **Validación**: Validación automática cuando se necesita
4. **Manejo de Errores**: Manejo consistente de excepciones
5. **Reutilización**: Métodos comunes en `BaseService`
6. **Mantenibilidad**: Código más limpio y organizado

## Migración de Servicios Existentes

Para migrar servicios existentes:

1. Cambiar la firma del método `execute`:
   ```php
   // Antes
   public function execute(mixed $data = null): Result
   
   // Después
   public function execute(mixed $params = null, array $options = []): Result
   ```

2. Usar los métodos de `BaseService` para extraer parámetros
3. Implementar validación si es necesario
4. Usar `executeOperation` para manejo de errores consistente

## Mejores Prácticas

1. **Siempre usar `executeOperation`** para manejo consistente de errores
2. **Extraer parámetros con `getParam`** para flexibilidad
3. **Implementar validación** cuando los parámetros son críticos
4. **Usar mensajes constantes** de `BaseService` para consistencia
5. **Documentar reglas de validación** claramente 