# Plan de trabajo

Orden acordado. Cada bloque cumple las reglas de `ARQUITECTURA_BACKEND.md` y `ARQUITECTURA_FRONTEND.md`.

| # | Bloque | Estado |
|---|---|---|
| A | Permisos al día: `auth/me` + `useSessionSync` + Reverb | Hecho |
| B | Permisos por contexto (registrar cliente desde el crédito) | Hecho |
| — | Cargos al prestar (seguro, papelería) y entrega en varios medios | Hecho |
| 5 | Cobros: cuota, abono, "no pagó", ruta del día | Siguiente |
| C | Ficha completa del cliente con calificación | Pendiente |
| D | Detalle de ruta y cifras en el listado | Pendiente |
| E | Sin conexión con sincronización automática | Pendiente |
| F | Notificaciones push con la app cerrada (Firebase) | Pendiente |
| 6 | Caja y liquidación | Pendiente |

## C. Ficha del cliente

- `ClientScoreCalculator` (con tests) y `clients/show` con resumen: créditos por estado, total prestado y pagado, saldo, cuotas pagadas y vencidas, máximo de días de atraso, veces en mora, si fue moroso, puntualidad, calificación 0 a 100 con palabra (Excelente, Bueno, Regular, Riesgoso) y último pago.
- Pantalla: calificación (`AppScore`), cifras, crédito activo con cuotas, historial y línea de tiempo de pagos y visitas.

## D. Rutas

- Listado: capital invertido (en la calle), clientes activos, recaudo, vencido y uso de topes.
- Detalle (`routes-show`): cobradores, cartera por estado, invertido frente a recuperado y utilidad, cargos cobrados (`charges_by_name`), recaudo del día y la semana, clientes y créditos por aprobar. Caja y base con la fase 6.
- Quien trabaja en una ruta sin el módulo Rutas ve "Mi ruta" en su inicio.

## E. Sin conexión

Patrón: primero local y luego se sube. Dexie (IndexedDB) como base local, bandeja de salida de comandos con uuid generado en el celular, repositorios que leen del API o de la copia local, idempotencia en el servidor, que siempre vuelve a validar.

1. `GET sync/pull?route=&since=`: clientes de la ruta, créditos con cuotas, configuración, medios de pago, festivos, topes del cobrador y de la ruta. Solo cambios desde la última vez, con borrados.
2. Qué se puede sin señal:

| Acción | Sin señal | Validación local |
|---|---|---|
| Cobrar cuota / no pagó | Sí | monto ≤ saldo; se aplica a las cuotas locales |
| Registrar cliente | Sí | cédula contra la copia local; si al subir ya existía, se enlaza |
| Prestar / renovar | Sí, con tope | sin otro crédito abierto, monto ≤ tope sin conexión del negocio, del cobrador y de la ruta, paquete con menos de X horas |
| Crédito que necesita aprobación | No | "Necesita señal" |
| Aprobar, rechazar, anular, configuración, roles, usuarios, rutas | No | deshabilitado con aviso |
| Buscar cédula en otras rutas | No | solo la ruta guardada |

3. Motor: sube al volver la señal, al cambiar de red (`@capacitor/network`), al volver a la app, tras cada acción y cada 60 s con pendientes. Mide la señal (latencia a `/api/health` y tipo de red): con señal mala solo comandos pequeños; fotos y descarga completa cuando mejora. Reintentos con espera creciente y orden por dependencias (cliente → crédito → pago).
4. Backend: middleware y tabla de idempotencia, id del celular aceptado, `recorded_at` con tolerancia y tabla de rechazos de sincronización.
5. Conflictos: lo rechazado queda en "Para revisar" (cobrador) y en la vista del administrador.
6. Seguridad: se borra la base local al cerrar sesión o cambiar de usuario. Sin señal se trabaja con el token vencido; al volver se renueva antes de subir. Si no se puede, se pide entrar con el mismo usuario sin perder la cola.
7. Configuración nueva del negocio: tope de préstamo sin conexión y horas máximas del paquete.

## F. Notificaciones push

`@capacitor/push-notifications` con Firebase Cloud Messaging (Android, e iOS por Firebase) y tabla de tokens por dispositivo. Avisos: crédito por aprobar (supervisores), crédito aprobado o rechazado (cobrador) y cambio de permisos silencioso. Requiere el proyecto de Firebase, `google-services.json` y la llave APNs.
