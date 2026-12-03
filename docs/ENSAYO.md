# Ensayo de la sustentación

Objetivo: llegar a la presentación habiendo repetido la demo, con un plan B si algo falla. El guion está en `docs/SUSTENTACION.md` (3 minutos: 30 + 60 + 25 + 20 + 25 + 20 segundos).

## Antes de ensayar (una vez)
1. Terminal 1: `firebase emulators:start --project bankpick-dev`
2. Terminal 2, en `tools/seed`: define `$env:SEED_PASSWORD` (tu contraseña) y corre `node seed.js --yes`
3. Terminal 3: `flutter run -t lib/main_dev.dart --dart-define=USE_EMULATOR=true`
4. Entra como `ana.demo@example.com`. Deja abiertos: `localhost:4000`, el PR con CI en verde, `docs/ARCHITECTURE.md` y `graphify-out/graph.html`.
5. Después de cada ensayo, vuelve a correr el seed para dejar el saldo inicial.

## Rondas
Cronometra cada ronda con el celular y anota el resultado.

| Ronda | Fecha | Tiempo total | Qué se atoró | Qué corregí |
|---|---|---|---|---|
| 1 (leyendo el guion) | | | | |
| 2 (sin leer, con emuladores) | | | | |
| 3 (frente a alguien) | | | | |

Meta: 3 minutos o menos en la ronda 2, sin que falle nada en pantalla.

## Plan B (si algo no abre)
| Falla | Qué hago |
|---|---|
| Emuladores no levantan | Muestro las capturas de `docs/evidencias/` y explico el flujo con `docs/FLUJOS.md` |
| La app no abre en el emulador | Muestro el video de la demo (grábalo en la ronda 2) |
| El asistente con IA no responde | Digo que usa modelos de respaldo y límite de tiempo; muestro el flujo guiado con botones, que no depende de la IA |
| Sin internet | La demo corre en local (emuladores); solo el asistente con IA necesita red |
| Transferencia rechazada por saldo | Es un caso útil: explico que el servidor valida y la app muestra el error traducido |

## Preguntas que conviene tener listas (respuestas cortas)
- **¿Cómo se evita que una feature rompa otra?** Una prueba lee los imports y falla si el dominio toca data o presentación, o si aparece un acoplamiento nuevo entre features (`test/architecture/`).
- **¿Qué pasa al reiniciar la app con la sesión abierta?** Firebase restaura la sesión y se carga el perfil real desde Firestore; si el perfil falla, se usa el nombre de Firebase Auth.
- **¿Qué optimizaste en rendimiento?** Paginación con cursor, consulta con límite e índice por producto, caché de catálogos, estado que se libera y arranque con inicializaciones en paralelo. Los números medidos están en `docs/PERFORMANCE.md`.
- **¿Por qué no migraste `StateNotifier` a `Notifier`?** Sigue soportado en Riverpod 3; la migración toca 6 clases y sus pruebas, y se dejó documentada como deuda para no arriesgar la entrega.
- **¿Por qué no hay paquetes por feature (melos)?** La prueba de fronteras deja el código listo para extraerlos; no se hizo para no romper todos los imports antes de la entrega.
- **¿Qué hace la IA y qué no?** Propone y consulta herramientas de solo lectura; nunca mueve dinero. El usuario confirma y el servidor revalida topes, saldo y duplicados.
- **¿Qué revisaste tú a mano del código generado con IA?** Reglas de Firestore, seguridad de la API (verificación del token), topes y cuotas, y que no hubiera llaves en el repo.

## El día de la presentación
- Llega con los emuladores ya levantados y el seed corrido.
- Silencia notificaciones del sistema y cierra otras apps.
- Si te preguntan algo que no implementaste, dilo y explica qué harías (es mejor que improvisar).
