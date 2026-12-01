# Spec 009 — Notificaciones por acciones del usuario

## Problema
La app ya recibe notificaciones push (FCM) y las lista en la pantalla de notificaciones, pero el usuario no recibe ningún aviso cuando él mismo realiza una operación importante, como una transferencia.

## Historias
- Como usuaria, quiero recibir un aviso cuando una transferencia mía se realiza, para tener constancia inmediata.
- Como usuaria, quiero ver ese aviso después en la pantalla de notificaciones.

## Criterios de aceptación
1. Al completarse una transferencia (desde el formulario o desde el asistente) se agrega una notificación de tipo `transfer` a la bandeja de la app y se muestra una notificación local.
2. El texto indica el monto y los últimos 4 dígitos de la cuenta destino; si hubo comisión, también la comisión.
3. La notificación no incluye nombres, número de cuenta completo ni saldos.
4. Si la notificación local falla (por ejemplo, sin permiso), la bandeja se actualiza igual y la transferencia no se ve afectada.
5. Las operaciones fallidas o canceladas no generan aviso de éxito.

## Fuera de alcance
- Avisar al destinatario: requiere enviar FCM desde el servidor (Admin SDK desde la Cloud Function). Con el plan Spark no se puede desplegar la función, así que queda como hoja de ruta.
- Persistir el historial de notificaciones entre sesiones (hoy es solo en memoria).

## Seguridad
- Minimización de datos: solo monto, últimos 4 dígitos y comisión.
- Los permisos de notificación se solicitan con el flujo existente de `NotificationsService`.
