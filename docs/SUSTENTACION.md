# Guía de sustentación (borrador para ensayar)

Preguntas del panel (tomadas de la rúbrica) y puntos clave de respuesta. Completa con tus palabras y con lo que
realmente implementaste: el panel evalúa Conocimiento y Demostración.

## Arquitectura / Modularización
- Capas: data (Firebase, models freezed), domain (entities, repos abstractos, use cases), presentation (Riverpod + vistas).
- Desacople: el dominio depende de interfaces; las implementaciones viven en data.
- Nuevo feature: spec → carpeta de feature → ruta → tests, sin tocar otros features.
- Escalar: paquetes por feature en monorepo (melos) vs. microrepos; ventajas/costos de cada uno.

## Estado
- Por qué Riverpod: testeable, sin BuildContext, composición de providers.
- loading/error/success: clases selladas (login) y freezed (dashboard); evitar estados imposibles.

## Backend / Seguridad
- Firebase Auth (token ID gestionado por el SDK), rutas protegidas con `redirect`.
- Firestore: reglas deny-by-default, lectura solo del dueño, escrituras solo backend.
- Vulnerabilidades consideradas: credenciales en logs, CVV/PAN en BD, reglas abiertas, sesión en dispositivo compartido.

## Calidad / Testing / CI
- Clean code: `AppLogger`, sin código muerto, lints. SOLID: inversión de dependencias vía interfaces.
- Tests: use case, notifiers, widget; mocktail; `flutter test --coverage` en CI.

## IA
- Flujo SDD (spec→plan→tasks), `AGENTS.md`, MCP (Firebase/GitHub). Cómo validas: tests, revisión, CI.
- Riesgos: alucinaciones, filtración de secretos, código no entendido.

## Preguntas de cierre
- ¿Qué harías diferente? (DI con providers, `Failure` tipado, perfil por uid, no guardar CVV, paquetes por feature.)
- ¿Mayor reto? (coordinar capas y FCM en background; paginación con cursor.)
- ¿Cómo escalarías en BAM? (feature flags, observabilidad, backend para operaciones, pipelines por entorno.)


## Guion de demostración (3 minutos)
1. **(30 s) Qué es y cómo está hecho.** App bancaria Flutter con Clean Architecture por feature; el backend
   de transferencias es una Cloud Function en Python. Mostrar `docs/ARCHITECTURE.md` o el grafo (`graph.html`).
2. **(60 s) Transferencia en vivo (emuladores).** Entrar como Ana, transferir a la cuenta de Carlos, ver el saldo
   actualizado y el movimiento nuevo arriba. Mostrar en el panel del emulador (localhost:4000) los dos movimientos
   creados.
3. **(30 s) Seguridad.** Probar un monto mayor al saldo (error controlado). Explicar: el cliente no escribe datos
   bancarios, las reglas niegan todo por defecto, validación y transacción en el servidor, números enmascarados.
4. **(30 s) Calidad y CI.** Mostrar GitHub Actions en verde (analyze, test, pytest) y `/validar-cambios`.
5. **(30 s) IA con criterio.** Mostrar `specs/005-transferencias/`, el grafo (`graphify query`) y la evidencia MCP
   (reglas publicadas = `firestore.rules`). Decir qué se revisó a mano (ver `docs/IA.md`, sección 6).

### Respuestas cortas que conviene tener listas
- **¿Por qué una Cloud Function y no escribir desde la app?** Porque el cliente no es confiable: el servidor valida
  sesión, dueño, moneda y saldo, y la transacción evita estados a medias.
- **¿Por qué emuladores?** El despliegue de funciones requiere plan Blaze; el emulador reproduce el mismo flujo.
- **¿Qué haría después?** Idempotencia por clave de operación, movimientos por cuenta (`account_number`),
  mensajes de error por código y traducidos, y paquetes por feature.
- **¿Qué hace la IA y qué haces tú?** El agente propone; yo defino el diseño, reviso el código, ejecuto las
  pruebas y apruebo cada cambio.