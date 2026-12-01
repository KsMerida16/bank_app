# Plan 006 — Comisiones

1. `functions/transfer_rules.py`: constantes (`FEE_THRESHOLD` = Q 500, `FEE_RATE`, `MIN_FEE`, `MAX_FEE`), `calculate_fee`,
   `build_fee_movement`; `validate_transfer` y `apply_transfer` reciben `fee` (por defecto 0).
2. `functions/main.py`: calcula la comisión dentro de la transacción, valida, escribe el movimiento de
   comisión y devuelve `fee`.
3. App: `TransferReceipt.fee`, lectura de `fee` en el data source, texto informativo en el formulario y
   mensaje final con la comisión cobrada (l10n es/en).
4. Pruebas: `pytest` (reglas y orquestación) y prueba del notifier.

## Decisiones
- La regla vive en el servidor para que el cliente no decida montos.
- No se calcula la comisión en el cliente (evita duplicar la regla); el formulario solo la describe.
- Movimiento de comisión separado del débito: contabilidad más clara y auditable.
