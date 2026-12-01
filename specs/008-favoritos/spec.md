# Spec 008 — Cuentas favoritas

## Problema
Para transferir a un tercero hay que escribir el número de cuenta completo cada vez. Es lento y propenso a errores, sobre todo para usuarios mayores.

## Historias
- Como usuaria, quiero guardar una cuenta de destino con un alias (p. ej. "Carlos") para reutilizarla.
- Como usuaria, quiero tocar una favorita y que el número se llene solo en el formulario.
- Como usuaria, quiero eliminar una favorita que ya no uso.

## Criterios de aceptación
1. En el formulario de transferencia, la estrella junto al destino guarda el número escrito como favorita pidiendo un alias (1–30 caracteres).
2. Las favoritas se muestran como chips; al tocar uno se llena el destino.
3. Al eliminar un chip desaparece de la lista y de Firestore.
4. Alias vacío/largo o número fuera de 6–20 dígitos se rechaza con mensaje claro.
5. Guardar el mismo número otra vez reemplaza el alias (sin duplicados).
6. Cada usuario solo ve y modifica sus propias favoritas.

## Fuera de alcance
Editar el alias in situ, favoritas compartidas, asistente guiado (spec futura).

## Seguridad
- Ruta `users/{uid}/favorites/{numeroCuenta}` con campos `alias` y `account_number` únicamente.
- `firestore.rules`: solo el dueño lee/escribe; se valida tipo, tamaño del alias y formato del número. Es la única escritura del cliente (preferencias, no datos bancarios).
- La transferencia sigue ejecutándose solo en la Cloud Function; la favorita solo rellena el campo.
