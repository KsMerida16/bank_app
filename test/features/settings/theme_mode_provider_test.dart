import 'package:bank_app/features/settings/presentation/state/theme_mode_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('themeModeFromString', () {
    test('reconoce light y dark', () {
      expect(themeModeFromString('light'), ThemeMode.light);
      expect(themeModeFromString('dark'), ThemeMode.dark);
    });

    test('valor ausente o desconocido sigue al sistema', () {
      expect(themeModeFromString(null), ThemeMode.system);
      expect(themeModeFromString('system'), ThemeMode.system);
      expect(themeModeFromString('azul'), ThemeMode.system);
    });

    test('ida y vuelta conserva el modo', () {
      for (final mode in ThemeMode.values) {
        expect(themeModeFromString(themeModeToString(mode)), mode);
      }
    });
  });

  group('resolveBrightness', () {
    test('claro y oscuro ignoran al sistema', () {
      expect(
        resolveBrightness(ThemeMode.light, Brightness.dark),
        Brightness.light,
      );
      expect(
        resolveBrightness(ThemeMode.dark, Brightness.light),
        Brightness.dark,
      );
    });

    test('sistema usa el brillo del dispositivo', () {
      expect(
        resolveBrightness(ThemeMode.system, Brightness.dark),
        Brightness.dark,
      );
      expect(
        resolveBrightness(ThemeMode.system, Brightness.light),
        Brightness.light,
      );
    });
  });

  group('ThemeModeNotifier', () {
    test('por defecto es el del sistema', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      expect(container.read(themeModeProvider), ThemeMode.system);
    });

    test('setMode cambia el estado aunque no haya almacenamiento', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await container.read(themeModeProvider.notifier).setMode(ThemeMode.dark);
      expect(container.read(themeModeProvider), ThemeMode.dark);

      await container.read(themeModeProvider.notifier).setMode(ThemeMode.light);
      expect(container.read(themeModeProvider), ThemeMode.light);
    });
  });
}
