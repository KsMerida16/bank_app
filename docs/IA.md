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

## 6.1 Asistente guiado: decisión de diseño (workflow vs. agente)
Para ayudar a usuarios que no quieren navegar formularios se evaluó un bot con modelo de lenguaje. Se decidió construir primero un **asistente guiado sin LLM** (`specs/010-asistente-guiado/`), aplicando los criterios vistos en el curso de agentes:
- **Workflow antes que agente:** si el diagrama de flujo se puede dibujar de antemano (consultar, transferir, favoritas), un workflow es más predecible, barato y fácil de probar.
- **Defensa en capas:** botones y validación → confirmación humana → tope de monto → Cloud Function (invariantes en el servidor) → reglas de Firestore. Las reglas importantes no viven solo en la interfaz.
- **Datos no confiables:** lo que el usuario escribe (o el alias de una favorita) es un dato que se valida; nunca una instrucción.
- **Límites y escalamiento:** L1 (sin confirmar no hay transferencia), E1 (monto sobre Q 5,000), E2 (dos fallos seguidos).
- **Evals:** casos fijos con metas de seguridad en `docs/ASISTENTE-EVALS.md` y `test/features/transfers/assistant_controller_test.dart`.
- **Estándares:** reglas del agente de código en `AGENTS.md`, herramientas por MCP y procedimiento propio como skill (`/validar-cambios`).
Un asistente con LLM real queda como hoja de ruta: requiere llave de API, un backend que la proteja, trazas con datos enmascarados y las mismas defensas.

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