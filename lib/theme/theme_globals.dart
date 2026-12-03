import 'package:flutter/material.dart';

final ValueNotifier<ThemeMode> themeModeNotifier = ValueNotifier<ThemeMode>(
  ThemeMode.system,
);

void setThemeMode(ThemeMode mode) {
  if (themeModeNotifier.value == mode) return;
  themeModeNotifier.value = mode;
}
