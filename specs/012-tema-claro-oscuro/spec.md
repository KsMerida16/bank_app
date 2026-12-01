# Spec 012 — Tema claro / oscuro / del sistema

## Problema
La app estaba fija en modo oscuro (`ThemeMode.dark`) y el tema claro existía pero no se podía usar.

## Requisitos
- R1. En Ajustes > Seguridad, la opción "Tema" (donde estaba "Biometría") abre una pantalla con tres opciones: Claro, Oscuro y Usar la del sistema.
- R2. Por defecto se usa la del sistema: si el teléfono está en oscuro la app se ve oscura; si está en claro, clara.
- R3. La elección se guarda en el dispositivo (SharedPreferences, clave `theme_mode`) y se conserva al reiniciar.
- R4. El cambio se aplica al instante en toda la app (MaterialApp `themeMode` + `AppColorsScope`).
- R5. Las pantallas de Ajustes, Idioma, Transferencia y Dashboard usan colores del tema (sin blancos/azules fijos) para ser legibles en claro.
- R6. Textos en español e inglés (`theme`, `themeLight`, `themeDark`, `themeSystem`, `themeHint`).

## Diseño
- `theme_mode_provider.dart`: `ThemeModeNotifier`, `themeModeProvider`, `themeModeFromString`, `resolveBrightness`.
- `theme_view.dart`: `ThemePage` (ruta `/settings/theme`, `Routes.theme`).
- `theme/theme_helpers.dart`: `cardFill(context)` para fondos de tarjetas/campos según brillo.
- `main.dart`: `themeMode` desde el provider; el builder elige `LightColors` o `DarkColors` con `resolveBrightness`.

## Pruebas
- Automáticas: `test/features/settings/theme_mode_provider_test.dart`.
- Manuales: cambiar entre Claro/Oscuro/Sistema; con Sistema, cambiar el modo oscuro del emulador; reiniciar la app y verificar que se conserva; revisar legibilidad en Dashboard, Ajustes, Idioma, Transferencia y Asistente.
