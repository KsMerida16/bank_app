# Spec 007 — Movimientos por producto (tarjeta o cuenta)

## Contexto
El dashboard muestra un carrusel con la tarjeta y las cuentas del cliente, pero los movimientos salían todos
juntos. El cliente espera ver solo los movimientos del producto que tiene a la vista.

## Reglas
- Cada movimiento pertenece a un **producto**: el número de la cuenta o de la tarjeta (`product_id`).
- Al deslizar el carrusel, la lista muestra solo los movimientos de ese producto, recientes primero.
- Al abrir el dashboard se muestra el primer producto del carrusel (tarjeta, o cuenta si no hay tarjetas).
- Las transferencias quedan en la cuenta afectada: el débito y la comisión en la cuenta de origen y el
  crédito en la cuenta de destino. Las compras (supermercado, streaming, música) quedan en la tarjeta.
- La paginación ("cargar más") respeta el producto seleccionado; si se cambia de producto mientras carga,
  la respuesta vieja se descarta.
- El `product_id` lo escribe el servidor (Cloud Function); el cliente solo lo lee.

## Criterios de aceptación
- [x] Los movimientos de una transferencia incluyen `product_id` (débito, crédito y comisión).
- [x] El seed asigna `product_id` a todos los movimientos de demostración.
- [x] Índices compuestos `user_id + product_id + timestamp` (asc y desc).
- [x] El notifier filtra por producto y descarta respuestas viejas (pruebas).
- [ ] Verificado en la app con emuladores: cada tarjeta o cuenta muestra solo sus movimientos.

## Fuera de alcance
- Migrar movimientos antiguos sin `product_id` (no aparecen al filtrar; en la demo se vuelve a ejecutar el seed).
- Vista "ver todos" que junte los movimientos de todos los productos.
