import 'package:bank_app/features/settings/domain/entities/language_entity.dart';
import 'package:bank_app/theme/colors_scope.dart';
import 'package:bank_app/theme/theme_helpers.dart';
import 'package:flutter/material.dart';

class LanguageTile extends StatelessWidget {
  const LanguageTile({
    super.key,
    required this.language,
    required this.displayName,
    required this.isSelected,
    required this.onTap,
  });

  final LanguageEntity language;
  final String displayName;
  final bool isSelected;
  final VoidCallback onTap;

  String get flag {
    switch (language.code) {
      case 'es':
        return '🇬🇹';
      case 'en':
        return '🇺🇸';
      default:
        return '🌐';
    }
  }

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
              Text(flag, style: const TextStyle(fontSize: 28)),

              const SizedBox(width: 18),

              Expanded(
                child: Text(
                  displayName,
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
