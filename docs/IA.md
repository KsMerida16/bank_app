# Uso de IA y agentes en el proyecto

## 1. Herramientas
- **Claude Code** (agente de código): implementación asistida, revisión y diagnóstico de errores.
- **Spec-Driven Development**: cada funcionalidad nace en `specs/NNN-nombre/` (spec → plan → tareas).
- **AGENTS.md / CLAUDE.md**: reglas que el agente debe leer antes de tocar el repo.
- **Graphify**: mapa del repositorio como grafo de conocimiento para reducir contexto y tokens.
- **MCP**: Firebase y GitHub, configurados en `.mcp.json`.

## 2. Flujo de trabajo
1. Se redacta la spec (qué y por qué) y se acuerdan criterios de aceptación.
2. Se escribe el plan (capas, archivos, decisiones) y las tareas verificables.
3. Se implementa tarea por tarea con pruebas; se marca el checklist.
4. Se revisa el código generado, se ejecutan `flutter analyze`, `flutter test` y `pytest`, y el CI debe quedar en verde.
5. Los commits los hace la persona responsable, con Conventional Commits.

Ejemplo completo: `specs/005-transferencias/` (spec, plan y tareas) → función en `functions/` →
capa de dominio, datos y presentación en `lib/features/transfers/`.

## 3. Reglas para el agente (resumen de AGENTS.md y de la constitución)
- Arquitectura limpia por feature; el dominio no importa Flutter ni Firebase.
- Errores tipados con `Failure`; la capa de datos traduce con `mapToFailure()`.
- Sin credenciales, CVV ni números completos de tarjeta en código, logs o pruebas.
- Los datos bancarios solo se escriben desde Cloud Functions; las reglas de Firestore bloquean escrituras del cliente.
- Cambios en `firestore.rules` requieren revisión humana.
- MCP únicamente contra el entorno de desarrollo.

## 4. Graphify
Se generó el grafo de conocimiento del repositorio (`graphify-out/`):
- 299 archivos, 2,240 nodos, 3,360 relaciones y 122 comunidades.
- 98% de las relaciones se extrajo directamente del código; 2% son inferidas.
- Sin ciclos de importación detectados.
- Consulta de ejemplo: `graphify query "como fluye una transferencia"` conecta la spec 005,
  su plan y las clases `TransfersFunctionsDataSource`, `TransfersRepositoryImpl`, `TransferNotifier`
  y `transfer_rules.py`: trazabilidad de la especificación al código.
- Conexiones relevantes encontradas: la constitución (regla 1 y regla 4) se enlaza con
  la regla de dependencias de `AGENTS.md` y con `mapToFailure()`.
- Limitación observada: el primer análisis incluyó carpetas de plataforma (`windows/`, `linux/`),
  imágenes y archivos de localización, que añaden ruido; las actualizaciones se hacen sobre
  `lib`, `functions`, `test`, `specs` y `docs`.
- El hook local de Graphify (`.claude/settings.json`) no se versiona porque contiene la ruta del ejecutable de cada equipo; cada desarrollador lo genera con `graphify claude install`.

Evidencia: `graphify-out/GRAPH_REPORT.md`, `graphify-out/graph.html`, `graphify-out/graph.json`.

## 5. MCP
Configurados en `.mcp.json`: `firebase` y `github`. Por seguridad se habilitan de forma explícita y solo en desarrollo.
- Evidencia: consulta de solo lectura con el MCP de Firebase contra el proyecto `bankpick-dev`
  (plan Spark, sin facturación). Se usaron 3 herramientas de consulta: "Get Firebase Environment Info",
  `firebase_get_project` y `firebase_get_security_rules`. Cada llamada se aprobó manualmente.
- Resultado: el agente confirmó el proyecto activo y devolvió las reglas publicadas de Firestore
  (denegar por defecto, lectura solo del dueño, escrituras bloqueadas), que coinciden con `firestore.rules`.
- Hallazgo: se detectaron apps registradas de otro proyecto de Firebase (número distinto), ajeno a `bankpick-dev`.
- Capturas: `docs/evidencias/mcp-firebase-proyecto.png`, `mcp-firebase-reglas.png`, `mcp-firebase-aprobacion.png`.
- Regla aplicada: solo lectura, solo entorno dev, aprobación manual de cada llamada.
- Comparación con el archivo local: `firestore.rules` y las reglas publicadas coinciden (53 líneas).
  Limitación: se comparó el texto devuelto por el MCP, no byte a byte.
- Captura de la comparación: `docs/evidencias/mcp-firebase-comparacion.png`.

## 5.1 Skill propia del repo
`.claude/skills/validar-cambios/SKILL.md`: ejecuta `flutter analyze`, `flutter test`, `pytest` y `git status`
en orden, con condición de parada en el primer fallo y alertas de seguridad (credenciales, CVV, cambios en
`firestore.rules`). Es de solo lectura: no edita ni hace commits. Se invoca con `/validar-cambios`.
Captura de su ejecución: `docs/evidencias/skill-validar-cambios.png`.

## 6. Qué se revisó y corrigió a mano
- Los movimientos se paginaban en orden ascendente y los más recientes no se veían: se cambió a orden descendente y se amplió el tamaño de página.
- El enrutador se reconstruía en bucle al observar todo el estado de sesión: se limitó con `select`.
- La compilación fallaba por una versión de Flutter distinta a la esperada: se fijó la versión en el CI.
- Se retiró el CVV del modelo y del seed, y se enmascararon los números en los movimientos.
- Las llaves de Firebase se restringieron por paquete y huella SHA-1.
- Una captura de documentación mostraba el campo `card_cvv` en texto plano: se revisa y se retira o se reemplaza.

## 6.1 Asistente con IA: decisión de diseño (workflow + agente con herramientas MCP)
El asistente de la app tiene **dos entradas** (`specs/010-asistente-guiado/` y `specs/013-asistente-ia-mcp/`):
- **Flujo guiado por botones (workflow):** consultar saldo, ver favoritas y transferir paso a paso. Es predecible, barato y funciona aunque la IA no esté disponible.
- **Texto libre con IA (agente):** el usuario escribe en lenguaje natural ("manda 150 a Carlos", "¿cuánto cuesta enviar Q 1,000?"). Un modelo de lenguaje (Gemini; el proveedor es intercambiable con Claude), en la Cloud Function `assistant_chat`, entiende la consulta y **decide qué herramienta usar**: `get_balances`, `list_favorites`, `quote_fee` o `prepare_transfer`.
- **MCP:** esas herramientas están definidas con nombre, descripción y esquema JSON (`functions/bank_tools.py`) y se exponen también como **servidor MCP** (`functions/mcp_server.py`, stdio) para conectarlas a clientes como Claude Code o Claude Desktop, en solo lectura y contra el emulador/dev.
- **Defensa en capas:** el modelo solo ve herramientas que no mueven dinero → `prepare_transfer` devuelve una *propuesta* → la app la revalida (cuenta propia, destino válido, tope de Q 5,000) → el usuario confirma con un botón → `transfer_funds` valida otra vez en el servidor, con idempotencia → reglas de Firestore.
- **Datos no confiables:** el texto del usuario, los alias de favoritas y los resultados de las herramientas son datos, nunca instrucciones (indicado en el prompt y respaldado porque no existe una herramienta peligrosa).
- **Privacidad y costo:** el modelo nunca recibe números de cuenta completos (referencias `A1`, `A2` y cuentas enmascaradas `***1112`). La clave de la API vive solo en el servidor (`GEMINI_API_KEY`, nunca en la app ni en git). Hay tope de 40 consultas por usuario al día, mensajes de máximo 300 caracteres, 5 pasos por consulta y modelo económico configurable.
- **Límites y escalamiento:** L1 (sin confirmar no hay transferencia), E1 (monto sobre Q 5,000 se deriva), E2 (dos fallos seguidos), y si la IA no responde se invita a usar los botones.
- **Evals:** casos fijos con modelo simulado en `functions/tests/test_assistant_agent.py` y `test/features/transfers/assistant_ai_test.dart`, más `docs/ASISTENTE-EVALS.md`.
- **Estándares:** reglas del agente de código en `AGENTS.md`, herramientas por MCP y procedimiento propio como skill (`/validar-cambios`).

## 7. Límites y riesgos de usar IA
- El código generado puede compilar y aun así estar mal: se verifica con pruebas y con ejecución real en emuladores.
- Los textos generados se revisan para no incluir datos sensibles.
- El agente puede dar contexto desactualizado; el grafo y la documentación se regeneran tras cambios grandes.
- Decisiones de diseño, revisión del código y ejecución de pruebas son responsabilidad de la persona autora; el agente propone y la persona valida y aprueba cada cambio.

## 8. Cómo reproducir
- Backend: `cd functions && pip install -r requirements-dev.txt && pytest -q`.
- App: `flutter analyze && flutter test`.
- Demostración con emuladores: ver `AGENTS.md`, sección Comandos.
- Grafo: `pip install graphifyy && graphify install`, y en Claude Code `/graphify lib`.