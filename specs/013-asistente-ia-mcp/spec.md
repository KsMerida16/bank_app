# Spec 013 — Asistente con IA y herramientas MCP

## Problema
El asistente guiado (spec 010) solo entendía botones. El requisito pide un agente conectado a una IA que entienda lenguaje natural y decida qué herramienta MCP usar.

## Requisitos
- R1. El usuario puede escribir en lenguaje natural en el Asistente ("¿cuánto tengo?", "manda 150 a Carlos", "¿cuánto cuesta enviar Q 1,000?").
- R2. Un modelo de lenguaje (Gemini; intercambiable con Claude), en la Cloud Function `assistant_chat`, decide qué herramienta usar: `get_balances`, `list_favorites`, `quote_fee`, `prepare_transfer`.
- R3. Las herramientas se definen con nombre, descripción y esquema JSON (`functions/bank_tools.py`) y se publican como servidor MCP stdio (`functions/mcp_server.py`).
- R4. Ninguna herramienta mueve dinero. `prepare_transfer` devuelve una propuesta; la app la revalida y el usuario la confirma con un botón. La transferencia real la hace `transfer_funds`.
- R5. El modelo nunca recibe números de cuenta completos (referencias `A1`, `A2`; cuentas enmascaradas).
- R6. La clave de la API solo existe en el servidor (`GEMINI_API_KEY` o `ANTHROPIC_API_KEY`); nunca en la app ni en git (`functions/.env*` ignorado).
- R7. Límites: mensaje de máximo 300 caracteres, historial de 10 turnos, 5 pasos por consulta, 40 consultas por usuario al día, tope de Q 5,000 por propuesta.
- R8. Si la IA no está disponible o no está configurada, la app lo avisa y los botones siguen funcionando.
- R9. Texto del usuario, alias de favoritas y resultados de herramientas son datos, nunca instrucciones.

## Diseño
Flutter (caja de texto) → `assistant_chat` (auth + cuota + prompt) → bucle de herramientas (`assistant_agent.py`) → `BankTools` (solo lectura / propuesta) → respuesta + propuesta opcional → resumen en la app → confirmación → `transfer_funds`.

## Pruebas
- `functions/tests/test_assistant_agent.py`: modelo simulado; herramientas, límites, privacidad, texto malicioso, herramienta inventada, bucle, cliente HTTP sin filtrar la clave.
- `test/features/transfers/assistant_ai_test.dart`: propuesta válida, origen ajeno, sobre el límite, IA caída, historial, texto malicioso.
- Manual: con `functions/.env.local` y emuladores, probar consultas en lenguaje natural, una transferencia preparada y confirmada, y una petición maliciosa.
- Proveedor: `llm_from_env()` usa Gemini si existe `GEMINI_API_KEY` (modelo con `GEMINI_MODEL`) y, si no, Claude con `ANTHROPIC_API_KEY`. Cada proveedor tiene un adaptador; el bucle del agente y las herramientas son los mismos.
