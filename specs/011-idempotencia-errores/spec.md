# Spec 011 — Idempotencia de transferencias y errores traducidos

## Problema
1. Si la respuesta de una transferencia se pierde (señal débil, timeout) o el usuario toca dos veces, un reintento podría mover el dinero dos veces.
2. Los mensajes de error del servidor llegan siempre en español, aunque la app esté en inglés.

## Historias
- Como usuaria, quiero que un reintento de la misma transferencia no se cobre dos veces.
- Como usuaria, quiero ver los errores de la transferencia en el idioma de la app.

## Criterios de aceptación
1. La app genera un identificador de operación (`operationId`, 32 caracteres hexadecimales aleatorios) al iniciar una transferencia y lo reutiliza en los reintentos hasta que se complete, cancele o derive.
2. El backend, dentro de la misma transacción, guarda la operación (`operations/{uid}_{operationId}`) con los datos pedidos y el resultado.
3. Mismo identificador y mismos datos: devuelve el resultado original con `duplicate: true` y no mueve dinero.
4. Mismo identificador con datos distintos: rechaza con `already-exists` / `operation_conflict`.
5. Un intento fallido no consume el identificador: el reintento sí se ejecuta.
6. El identificador es opcional (compatibilidad) y se valida: `^[A-Za-z0-9_-]{16,64}$`.
7. Cada error de negocio del backend incluye un `reason` estable; la app lo traduce a es/en y, si no lo conoce, muestra el mensaje original.

## Seguridad
- El identificador es por usuario (prefijo `uid`): nadie puede reutilizar el de otra persona.
- La colección `operations` solo la escribe el backend (Admin SDK); las reglas la niegan al cliente por defecto.
- No se guardan datos sensibles: números de cuenta, monto y resultado de la transferencia.

## Notas de operación
- Conviene configurar una política TTL de Firestore sobre `operations.created_at` (p. ej. 7 días) para que la colección no crezca sin límite. Requiere proyecto con facturación; en el emulador no aplica.

## Fuera de alcance
- Idempotencia para otras operaciones (hoy solo transferencias).
