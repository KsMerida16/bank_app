# Plan 007 — Movimientos por producto

1. Backend: `build_movements` y `build_fee_movement` agregan `product_id` (número de cuenta).
2. Seed: `product_id` = tarjeta (compras) o cuenta (transferencias).
3. Firestore: índices compuestos `user_id + product_id + timestamp` en `firestore.indexes.json`.
4. Datos: `getMovementsByPage(..., {productId})` agrega el filtro `product_id` cuando viene.
5. Dominio: repositorio y caso de uso reenvían `productId` (parámetro opcional).
6. Estado: `DashboardNotifier.selectProduct` recarga la primera página del producto; guarda el producto
   seleccionado y una versión para descartar respuestas viejas; `loadMoreMovements` usa el mismo producto.
7. UI: `CardsCarousel.onProductChanged` avisa qué producto queda visible; el dashboard llama `selectProduct`.

## Decisiones
- No se agregó el campo al modelo `Movement` (no se muestra): evita regenerar código de freezed.
- El filtro es del lado del servidor (consulta) para no traer movimientos que no se muestran.
