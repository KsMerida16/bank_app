# Uso de IA: prompts y verificación (HU 7.1)

Este proyecto se desarrolló con un asistente de IA bajo el flujo **Spec Driven Development**: primero la spec
(`specs/NNN-*/`), luego el código y las pruebas, y siempre revisión humana antes de cada commit. Los commits y los
Pull Requests los hace la autora; la IA no tiene acceso de escritura al repositorio remoto.

## Reglas de trabajo con la IA
- La IA propone; la persona ejecuta `flutter analyze`, `flutter test` y `pytest` y decide.
- Nunca se comparten claves ni contraseñas con la IA (ver "Errores de la IA y de mi proceso").
- `AGENTS.md` y `CLAUDE.md` fijan las reglas del repo; la skill `/validar-cambios` repite analyze + tests + pytest.
- Los cambios que tocan reglas de seguridad (`firestore.rules`) requieren revisión humana.

## Prompts usados y resultado
| # | Prompt (resumen fiel) | Resultado | Cómo se verificó |
|---|---|---|---|
| 1 | "En Ajustes, donde dice Biometría, coloca la opción Tema" con Claro, Oscuro y Sistema, con las opciones al estilo de las de idioma | `ThemeModeNotifier`, `ThemePage`, claves l10n, spec `012-tema-claro-oscuro` | Test `theme_mode_provider_test` y prueba manual en los tres modos |
| 2 | "El modo claro no se ve bien: la barra inferior se ve entre gris y blanco y el carrusel parece tener neblina" (con capturas) | Barra inferior blanca con divisor; degradado opaco de las tarjetas en modo claro | Prueba visual en el emulador |
| 3 | "El agente debe estar conectado a una IA, entender lenguaje natural y decidir qué MCP usar" | Cloud Function `assistant_chat` con bucle de herramientas (`bank_tools.py`), servidor MCP (`mcp_server.py`), spec `013-asistente-ia-mcp` | 92 pruebas pytest, `assistant_ai_test`, casos de `docs/ASISTENTE-EVALS.md` |
| 4 | "Usaré Gemini (clave gratuita), modifica lo que corresponda" | Adaptador Gemini intercambiable con Claude (`llm_from_env`) | Pruebas del adaptador y prueba manual con la clave propia |
| 5 | "Cuando piense, muestra tres puntos que se muevan como en WhatsApp" | `_TypingBubble` con animación | Prueba manual |
| 6 | "Dejó de funcionar: empezó bien pero ya no" (con el log) | Diagnóstico: el emulador mata la función a los 60 s; se acotó cada intento (20 s) y el total (48 s) con respaldo entre modelos | Test `presupuesto_total` y prueba manual |
| 7 | "Quita el `as dynamic`, mueve cuentas y usuarios a `features`, agrega widget test del formulario y caché de catálogos" | Refactor del dashboard, carpetas movidas, tests `transfer_form_test` y `catalogs_repository_cache_test` | `flutter analyze` y `flutter test` |
| 8 | "En la notificación el monto y la cuenta están intercambiados" (con captura) | Corrección del orden de argumentos de `transferNotifBody` | Nueva transferencia en el emulador |
| 9 | "Haz una API en Node + TypeScript con JWT" | Carpeta `api/` (Express, middleware JWT, 41 pruebas), spec `014-api-node-ts` | `npm run typecheck` y `npm test` |
| 10 | "Haz que la app consuma la API y quita todos los comentarios del código" | `TransfersApiDataSource` (activable con `API_BASE_URL`), prueba `transfers_api_data_source_test`, código sin comentarios | `flutter analyze`, `flutter test`, y verificación de que el código no cambió salvo los comentarios |

> Completa esta tabla con los prompts de las primeras etapas del proyecto (SDD, DI y errores tipados,
> comisiones, favoritas, idempotencia, notificaciones, skill `/validar-cambios`, Graphify) que quieras mostrar.

## Errores de la IA y cómo se detectaron (calidad)
- **Modelo no disponible:** recomendó `gemini-2.5-flash`; la API respondió 404 (ya no está disponible para cuentas
  nuevas). Se detectó al leer el error real y se cambió a una lista de modelos con respaldo.
- **Dependencia incompatible:** `mcp` 2.x cambió su API; se fijó `mcp>=1.2,<2` tras verificar con pruebas.
- **Argumentos en orden equivocado:** en la notificación, el generador de l10n ordena los parámetros
  alfabéticamente; el error se vio en el dispositivo y se corrigió.
- **Pruebas con importaciones viejas:** tras mover carpetas, un test nuevo seguía importando `core/accounts`;
  el analizador lo marcó y se corrigió.
- **Credenciales:** una clave pegada por error en una conversación se considera comprometida y se revoca; las
  claves viven solo en `functions/.env.local` (ignorado por git) y, en producción, en Secret Manager.

## Prompt del agente en producción
El prompt de sistema del asistente está en `functions/assistant_agent.py` (`SYSTEM_PROMPT`): solo texto plano, sin
revelar referencias internas, trata el texto del usuario y los resultados de las herramientas como datos y nunca
ejecuta transferencias. Sus defensas y evaluaciones: [`IA.md`](IA.md) y [`ASISTENTE-EVALS.md`](ASISTENTE-EVALS.md).
