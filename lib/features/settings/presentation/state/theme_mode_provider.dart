import 'package:bank_app/core/utils/local_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Clave en SharedPreferences donde se guarda la preferencia de tema.
const themeModePrefKey = 'theme_mode';

/// Convierte el texto guardado a [ThemeMode]. Cualquier valor desconocido
/// (o ausente) devuelve [ThemeMode.system].
ThemeMode themeModeFromString(String? value) {
  switch (value) {
    case 'light':
      return ThemeMode.light;
    case 'dark':
      return ThemeMode.dark;
    default:
      return ThemeMode.system;
  }
}

String themeModeToString(ThemeMode mode) => mode.name;

/// Brillo efectivo: si el modo es "sistema" se usa el del dispositivo.
Brightness resolveBrightness(ThemeMode mode, Brightness platform) {
  switch (mode) {
    case ThemeMode.light:
      return Brightness.light;
    case ThemeMode.dark:
      return Brightness.dark;
    case ThemeMode.system:
      return platform;
  }
}

/// Guarda y expone el tema elegido. Por defecto sigue al sistema.
class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    try {
      return themeModeFromString(
        LocalStorage().prefs.getString(themeModePrefKey),
      );
    } catch (_) {
      // Almacenamiento no inicializado (por ejemplo en pruebas).
      return ThemeMode.system;
    }
  }

  Future<void> setMode(ThemeMode mode) async {
    state = mode;
    try {
      await LocalStorage().prefs.setString(
        themeModePrefKey,
        themeModeToString(mode),
      );
    } catch (_) {
      // Si no se puede persistir, el cambio sigue valiendo en esta sesión.
    }
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);
