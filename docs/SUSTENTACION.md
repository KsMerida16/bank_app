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
2. **(60 s) Transferencia en vivo (Firebase real, proyecto `bankpick-dev`).** Entrar como Ana, tocar el chip favorito "Carlos" (llena la
   cuenta destino), transferir Q 600: se muestra el aviso de comisión (1 %, desde Q 500). Ver el saldo actualizado
   y, en el carrusel, que cada tarjeta/cuenta muestra solo sus movimientos (transferencia y comisión). Mostrar en la
   consola de Firebase (Firestore → Datos → `movs`) los movimientos creados y, en Functions, `transfer_funds` y
   `assistant_chat` desplegadas.
3. **(25 s) Seguridad.** Probar un monto mayor al saldo (error controlado). Explicar: el cliente no escribe datos
   bancarios, las reglas niegan todo por defecto, validación y transacción en el servidor, números enmascarados.
4. **(20 s) Calidad y CI.** Mostrar GitHub Actions en verde (analyze, test, pytest) y `/validar-cambios`.
5. **(25 s) Asistente y notificaciones.** Abrir "Asistente", consultar saldo y transferir paso a paso con confirmación;
   mostrar la notificación local y el elemento en la pantalla de notificaciones. Mencionar el tope de Q 5,000 y que
   el servidor valida igual. Si Gemini no responde (cuota o red), el asistente muestra un mensaje de respaldo, ofrece
   los botones y no mueve dinero (falla controlada).
6. **(20 s) IA con criterio.** Mostrar `specs/005-transferencias/`, el grafo (`graphify query`) y la evidencia MCP
   (reglas publicadas = `firestore.rules`). Decir qué se revisó a mano (ver `docs/IA.md`, sección 6).

### Extra: API en Node.js + TypeScript con JWT (45 s, opcional)
1. Terminal: `cd api` y `npm run dev` (variables de `api/README.md`). Mostrar `docs/FLUJOS.md` (diagrama de arquitectura).
2. Sin token: `Invoke-RestMethod http://localhost:3000/accounts` → error 401 (la API está protegida).
3. Con el JWT del usuario demo: `/accounts` devuelve sus cuentas y `POST /transfers` transfiere; repetir el mismo
   `operationId` devuelve `duplicate` sin mover dinero.
4. Opcional: correr la app con `--dart-define=API_BASE_URL=http://10.0.2.2:3000` y hacer una transferencia desde la
   pantalla: pasa por la API (se ve la petición en la terminal de la API).

### Respuestas cortas que conviene tener listas
- **¿Por qué una Cloud Function y no escribir desde la app?** Porque el cliente no es confiable: el servidor valida
  sesión, dueño, moneda y saldo, y la transacción evita estados a medias.
- **¿Por qué emuladores?** El despliegue de funciones requiere plan Blaze; el emulador reproduce el mismo flujo.
- **¿Por qué la comisión se calcula en el servidor?** Porque el cliente no es confiable: si la calculara la app,
  se podría alterar. La app solo la muestra de forma informativa; la Cloud Function la calcula y la cobra en la
  misma transacción.
- **¿Qué regla de comisión usan?** Sin comisión entre cuentas propias ni por debajo de Q 500; desde Q 500, 1 %
  con máximo Q 50. Está en `functions/transfer_rules.py` con pruebas.
- **¿Cómo filtran los movimientos por producto?** Cada movimiento guarda `product_id` (número de cuenta o de
  tarjeta) y la consulta usa un índice compuesto `user_id + product_id + timestamp`.
- **¿Por qué las favoritas sí se escriben desde el cliente?** Son preferencias del usuario, no datos bancarios;
  las reglas limitan la escritura al dueño y validan alias y número. Transferir sigue pasando por la Cloud Function.
- **¿Qué pasa si se pierde la respuesta de una transferencia y el usuario reintenta?** Cada transferencia lleva un
  identificador de operación. El servidor lo guarda en la misma transacción: si llega otra vez con los mismos datos,
  devuelve el resultado original sin mover dinero; con datos distintos, lo rechaza. Un intento fallido no consume el
  identificador.
- **¿El asistente usa IA?** Sí, en texto libre: un modelo de Gemini corre en la Cloud Function `assistant_chat` (el proveedor es intercambiable: también admite Claude), entiende
  lenguaje natural y decide qué herramienta MCP usar (saldos, favoritas, comisión, preparar transferencia). Los botones
  siguen como alternativa si la IA no está disponible. La clave de la API solo vive en el servidor.
- **¿Qué es el MCP del proyecto?** Las herramientas del banco tienen nombre, descripción y esquema; se usan en el agente
  y se publican como servidor MCP (`functions/mcp_server.py`) para clientes como Claude Code. Ninguna mueve dinero.
- **¿Por qué la IA no ejecuta la transferencia?** Porque el modelo puede equivocarse o ser engañado. Solo *prepara*
  una propuesta; la app la revalida, el usuario confirma con un botón y el servidor valida otra vez.
- **¿Cómo evitan que el asistente haga algo no autorizado?** Defensa en capas: botones y validación de entrada,
  confirmación humana (L1), tope de monto (E1), derivación tras dos fallos (E2) y validación final en la Cloud
  Function. Lo escrito por el usuario es un dato, nunca una instrucción; hay pruebas para ese caso.
- **¿Cómo lo probaron?** Casos fijos tipo evals, con el caso de texto malicioso, en
  `test/features/transfers/assistant_controller_test.dart`, `assistant_ai_test.dart`,
  `functions/tests/test_assistant_agent.py` (modelo simulado) y `docs/ASISTENTE-EVALS.md`.
- **¿Qué notificaciones envía la app?** Al completar una transferencia: notificación local y registro en la pantalla
  de notificaciones, sin datos sensibles. Avisar al destinatario requiere FCM desde el servidor.
- **¿Qué haría después?** Idempotencia por clave de operación, mensajes de error por código y traducidos,
  asistente guiado y con IA,
  y paquetes por feature.
- **¿Qué hace la IA y qué haces tú?** El agente propone; yo defino el diseño, reviso el código, ejecuto las
  pruebas y apruebo cada cambio.
- **¿Qué hace la API de Node si ya existe la Cloud Function?** Es la API REST que consume la app: valida el formato,
  autentica el JWT y comprueba que las cuentas sean del usuario; la transferencia la delega en la función de Python para
  que las reglas de negocio, las comisiones y la idempotencia vivan en un solo lugar.
- **¿Cómo protegen la API?** Middleware JWT: exige `Authorization: Bearer` con el ID token de Firebase y lo verifica con
  `firebase-admin` (firma, emisor y vencimiento). El `uid` sale del token, nunca del cuerpo. Sin token, 401.
- **¿La app usa la API?** Sí, para transferir cuando se ejecuta con `--dart-define=API_BASE_URL=...`; por defecto usa la
  Cloud Function directamente. Ambas rutas dan el mismo resultado porque comparten el mismo contrato.
- **¿Por qué dos backends (Python y Node)?** Cada uno tiene su responsabilidad: Python concentra las reglas de negocio y
  las transacciones; Node expone la API REST segura para la app. Así se puede cambiar uno sin tocar al otro.
- **¿Cómo documentaron la API?** Contrato OpenAPI (`api/openapi.yaml`), `api/README.md` y 41 pruebas con jest y supertest.
- **¿Dónde están los diagramas?** `docs/FLUJOS.md` (Mermaid): arquitectura, transferencia, login, asistente y CI.
- **¿Cómo usaron la IA y cómo la verificaron?** `docs/PROMPTS.md`: prompts, resultado, cómo se verificó y los errores
  de la IA que se detectaron (modelo no disponible, dependencia incompatible, argumentos en orden equivocado).
