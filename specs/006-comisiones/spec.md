# Spec 006 — Comisiones en transferencias

## Contexto
El modelo de negocio de BAM App incluye comisiones por transferencias como vía de ingreso.
Las transferencias ya se ejecutan en el servidor (spec 005); esta spec agrega el cobro de la comisión.

## Reglas de negocio
- Entre cuentas del mismo cliente: **sin comisión**.
- A terceros, montos **menores a Q 500.00**: **sin comisión**.
- A terceros, montos **desde Q 500.00**: **1 % del monto**, máximo **Q 50.00** (redondeo a centavos, `Decimal`).
- La comisión la calcula **siempre el servidor**; el cliente no la envía ni puede alterarla.
- El origen paga monto + comisión; el destino recibe solo el monto.
- El saldo del origen debe cubrir monto + comisión; si no, se rechaza sin escribir nada.
- La comisión se registra como un movimiento propio ("Comisión por transferencia", categoría `Fee`) del origen.
- La respuesta de la función incluye `fee`.

## Criterios de aceptación
- [x] Transferencia a un tercero descuenta monto + comisión y el destino recibe solo el monto.
- [x] Transferencia entre cuentas propias no cobra comisión ni crea movimiento de comisión.
- [x] Sin comisión bajo Q 500.00 (pruebas con Q0.01 y Q499.99); comisión desde Q 500.00 y máximo Q 50.00 (pruebas con Q500 y Q50,000).
- [x] Saldo insuficiente por la comisión: error y ningún dato escrito.
- [x] Los tres movimientos tienen `timestamp` distinto (es el cursor de paginación).
- [ ] La app informa la regla de comisión en el formulario y muestra la comisión cobrada al terminar.

## Fuera de alcance
- Acreditar la comisión a una cuenta de ingresos del banco (siguiente paso).
- Comisiones por moneda, por canal o por tipo de cliente.
