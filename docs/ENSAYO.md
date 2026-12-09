# Ensayo de la sustentación

Objetivo: llegar a la presentación habiendo repetido la demo, con un plan B si algo falla. El guion está en `docs/SUSTENTACION.md` (3 minutos: 30 + 60 + 25 + 20 + 25 + 20 segundos).

## Antes de ensayar (una vez)
La demo corre contra **Firebase real** (proyecto `bankpick-dev`, plan Blaze), no contra emuladores.
1. Una sola vez: `firebase deploy --only firestore:rules,firestore:indexes,functions --project bankpick-dev` y el seed (ver `README.md`). Espera a que el índice compuesto de `movs` diga "Habilitado" en la consola.
2. Abre el emulador Android (o el celular) y corre: `flutter run -t lib/main_dev.dart` (sin `USE_EMULATOR`). En el log debe verse `[EMULATORS] DESACTIVADOS: usando Firebase real`.
3. Entra como `ana.demo@example.com`. Deja abiertos: la consola de Firebase (Firestore → Datos → `movs` y Functions), el PR con CI en verde, `docs/ARCHITECTURE.md` y `graphify-out/graph.html`.
4. Cada ensayo crea movimientos reales y cambia saldos. Para volver al saldo inicial, corre otra vez el seed contra Firebase real (ver `README.md`).
5. El asistente usa Gemini con la llave en `functions/.env.bankpick-dev` (fuera del repo). Si la cuota se agota, la app muestra el respaldo con botones: es parte de la demo de falla controlada.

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
- Llega con el emulador/celular ya corriendo la app, la sesión de Ana iniciada y la consola de Firebase abierta en `movs`.
- Ten a mano el video y las capturas de respaldo (plan B) por si falla la red o Firebase.
- Silencia notificaciones del sistema y cierra otras apps.
- Si te preguntan algo que no implementaste, dilo y explica qué harías (es mejor que improvisar).
