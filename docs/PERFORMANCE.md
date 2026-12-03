# Rendimiento: qué se optimizó y cómo medirlo

## Decisiones ya implementadas
| Tema | Decisión | Dónde |
|---|---|---|
| Lecturas de Firestore | Movimientos paginados con cursor (`timestamp`), página de 10, orden descendente | `firebase_movements_data_source.dart` |
| Consultas por producto | Una sola consulta con filtro `user_id + product_id` y límite; índice compuesto para evitar escaneos | `firestore.indexes.json` |
| Estado | Providers `autoDispose` en transferencias y favoritas; el estado se libera al salir de la pantalla | `transfer_notifier.dart`, `favorites_notifier.dart` |
| Protección ante cargas repetidas | Versiones de selección (`_selectionVersion`) para descartar respuestas viejas al cambiar de tarjeta | `dashboard_notifier.dart` |
| Reconstrucciones | `select` en el router para no reconstruirlo con cada cambio de sesión | `router.dart` |
| Catálogos | Caché en memoria por tabla: una sola consulta a Firestore por sesión | `catalogs_repository_impl.dart` |
| Arranque | Firebase, el archivo de entorno y las preferencias se inicializan en paralelo (`Future.wait`) en vez de una tras otra; el tiempo se registra en consola (`Arranque hasta runApp`) | `main.dart` |
| Operación crítica | Transferencia atómica en una sola transacción del servidor (menos viajes de red) | `functions/main.py` |

## Medición (completar con tus números)
Limitación: no hay dispositivo físico, así que los tiempos absolutos del emulador son una **referencia relativa**, no un valor de producción. Anótalo en la sustentación.

### 1. Tiempo hasta el primer frame
```bash
flutter run -t lib/main_dev.dart --profile --trace-startup --dart-define=USE_EMULATOR=true
```
Si el emulador no admite `--profile`, usa el modo debug solo como referencia. El resultado queda en `build/start_up_info.json` (`timeToFirstFrameMicros`).

### 2. Fluidez del dashboard (DevTools → Performance)
1. Con la app corriendo, abre DevTools desde VS Code (Dart: Open DevTools).
2. Pestaña **Performance** → grabar mientras desplazas los movimientos y cambias de tarjeta en el carrusel.
3. Anota los frames lentos (jank) y la duración máxima de un frame.

### 3. Lecturas a Firestore (UI del emulador, `localhost:4000`)
1. Abre **Firestore → Requests** (o la pestaña de peticiones) y limpia la lista.
2. Entra al dashboard y anota cuántas lecturas hace la carga inicial.
3. Cambia de tarjeta y anota las lecturas de esa acción (debe ser una consulta por cambio, con límite 10).

### 4. Memoria (DevTools → Memory)
Anota el uso tras abrir el dashboard y tras entrar y salir 5 veces de la pantalla de transferencias (no debe crecer sin parar).

## Pasos exactos (PowerShell, emuladores ya levantados)
1. En la carpeta del proyecto: `flutter run -t lib/main_dev.dart --profile --dart-define=USE_EMULATOR=true`. Si el emulador no admite `--profile`, usa `flutter run` (debug) y dilo en la tabla (columna Entorno).
2. Arranque: al abrir la app, la consola muestra `[INFO] Arranque hasta runApp: N ms`; anota ese valor (repite 3 veces y usa la mediana). Primer frame: cierra la app, vuelve a abrirla con `flutter run --trace-startup --profile ...` y lee `build\start_up_info.json` (`timeToFirstFrameMicros`, divide entre 1000 para ms).
3. Frames lentos: abre DevTools (Dart: Open DevTools) → Performance → graba 20 segundos desplazando movimientos y cambiando de tarjeta → anota cuántos frames aparecen en rojo y la duración máxima.
4. Lecturas: `http://localhost:4000` → Firestore → Requests; limpia, entra al dashboard (carga inicial) y luego cambia de tarjeta una vez.
5. Memoria: DevTools → Memory → anota el valor tras abrir el dashboard y tras entrar y salir 5 veces de Transferencias.
6. Copia los valores en la tabla de abajo, con fecha y entorno (emulador Android, Firebase Emulator Suite).

Si por tiempo no alcanzas a medir, en la sustentación di qué se optimizó (tabla de decisiones de arriba) y que la medición en dispositivo físico queda como mejora futura; no inventes cifras.

## Tabla de resultados
| Métrica | Valor | Fecha | Entorno |
|---|---|---|---|
| Primer frame | | | |
| Frames lentos al desplazar movimientos | | | |
| Lecturas en la carga inicial | | | |
| Lecturas al cambiar de tarjeta | | | |
| Memoria tras 5 entradas a transferencias | | | |

## Mejoras futuras
- Medir en un dispositivo físico y con Firebase real.
- Persistencia local del historial de notificaciones.
