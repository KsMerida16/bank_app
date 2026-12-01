import 'package:bank_app/features/settings/presentation/state/theme_mode_provider.dart';
import 'package:bank_app/l10n/app_localizations.dart';
import 'package:bank_app/theme/colors_scope.dart';
import 'package:bank_app/theme/theme_helpers.dart';
import 'package:bank_app/widgets/custom_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ThemePage extends ConsumerWidget {
  const ThemePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = AppColorsScope.of(context);
    final t = AppLocalizations.of(context)!;
    final current = ref.watch(themeModeProvider);

    final options = <(ThemeMode, String, IconData)>[
      (ThemeMode.light, t.themeLight, Icons.light_mode_outlined),
      (ThemeMode.dark, t.themeDark, Icons.dark_mode_outlined),
      (ThemeMode.system, t.themeSystem, Icons.phone_android),
    ];

    return Scaffold(
      backgroundColor: c.background,
      appBar: CustomAppBar(title: t.theme),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 20),
        children: [
          for (final option in options)
            _ThemeTile(
              key: ValueKey('theme_${option.$1.name}'),
              label: option.$2,
              icon: option.$3,
              isSelected: option.$1 == current,
              onTap: () =>
                  ref.read(themeModeProvider.notifier).setMode(option.$1),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Text(
              t.themeHint,
              style: TextStyle(color: c.textSecondary, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

/// Opción de tema con el mismo estilo que las opciones de idioma.
class _ThemeTile extends StatelessWidget {
  const _ThemeTile({
    super.key,
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColorsScope.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardFill(context),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isSelected ? c.primary : Colors.transparent,
              width: 2,
            ),
          ),
          child: Row(
            children: [
              Icon(icon, size: 28, color: c.textPrimary),
              const SizedBox(width: 18),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: c.textPrimary,
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: isSelected
                    ? Icon(
                        Icons.check_circle,
                        key: const ValueKey(1),
                        color: c.primary,
                        size: 28,
                      )
                    : const SizedBox(key: ValueKey(2)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
