# 005 — Transferencias entre cuentas (backend en Python)

## Objetivo
Permitir que un cliente transfiera dinero desde una de sus cuentas a otra cuenta del banco, con
validación y escritura en el servidor. El cliente nunca escribe saldos ni movimientos.

## Criterios de aceptación
- [x] Solo un usuario autenticado puede transferir (si no, `unauthenticated`).
- [x] La cuenta de origen debe pertenecer al usuario (`permission-denied` si no).
- [x] La cuenta de destino debe existir (`not-found`).
- [x] Origen y destino no pueden ser la misma cuenta (`invalid-argument`).
- [x] Ambas cuentas deben tener la misma moneda (`failed-precondition`).
- [x] El saldo de origen debe cubrir el monto (`failed-precondition`).
- [x] Monto: mayor que cero, máximo 2 decimales y tope por transferencia (Q 50,000.00).
- [x] Nota opcional, texto plano, máximo 100 caracteres.
- [x] Los saldos y los dos movimientos (débito y crédito) se escriben en UNA transacción atómica.
- [x] Los números de cuenta se guardan enmascarados en el movimiento (`****1234`).
- [x] La app muestra el error del servidor sin cerrarse y refresca el dashboard al éxito.
- [x] Las reglas de Firestore siguen bloqueando toda escritura desde el cliente.
- [x] Mensajes de error traducidos por código de motivo (hoy el servidor responde en español).
- [x] Movimientos asociados a una cuenta (`product_id` = número de cuenta) para filtrar por cuenta.
- [x] Idempotencia (clave de operación) para evitar duplicados por reintentos.

## Riesgos
Doble envío por reintento de red; condiciones de carrera entre dos transferencias simultáneas
(mitigado con transacción); fuga de datos de otros usuarios (mitigado con reglas y validación de dueño);
el monto se transmite como texto y se convierte a `Decimal` en el servidor para evitar errores de
punto flotante.