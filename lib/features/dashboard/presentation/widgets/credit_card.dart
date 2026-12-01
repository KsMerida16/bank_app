import 'dart:ui' as ui show FontFeature;
import 'package:bank_app/features/dashboard/presentation/widgets/color_utils.dart';
import 'package:bank_app/l10n/app_localizations.dart';
import 'package:bank_app/theme/app_colors.dart';
import 'package:bank_app/theme/theme_helpers.dart';
import 'package:flutter/material.dart';

class CreditCard extends StatelessWidget {
  const CreditCard({
    super.key,
    required this.c,
    required this.userName,
    required this.cardNumber,
    required this.expiryDate,
    required this.productLabel,
  });

  final AppColors c;
  final String userName;
  final String cardNumber;
  final String expiryDate;
  final String productLabel;

  @override
  Widget build(BuildContext context) {
    final surface = blendColors(
      c.surface,
      Colors.white.withValues(alpha: 0.02),
    );
    final t = AppLocalizations.of(context)!;
    final isLight = Theme.of(context).brightness == Brightness.light;
    final darkGrad = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        blendColors(c.primary, surface).withValues(alpha: 0.65),
        c.primary.withValues(alpha: 0.85),
      ],
    );
    final grad = isLight ? opaqueProductGradient(c) : darkGrad;

    return Container(
      height: 190,
      decoration: BoxDecoration(
        gradient: grad,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Stack(
        children: [
          // Círculos decorativos
          Positioned(
            right: -40,
            bottom: -30,
            child: _CircleBlob(
              diameter: 160,
              color: Colors.black.withValues(alpha: 0.15),
            ),
          ),
          Positioned(
            right: 40,
            bottom: -20,
            child: _CircleBlob(
              diameter: 120,
              color: Colors.black.withValues(alpha: 0.12),
            ),
          ),

          // Contenido de la tarjeta
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Fila superior: chip + marca
                Row(
                  children: [
                    _CardChip(c: c),
                    const Spacer(),
                    _MastercardMark(),
                  ],
                ),
                const Spacer(),
                // Número principal
                Text(
                  _formattedCardNumber(cardNumber),
                  style: TextStyle(
                    color: c.onPrimary,
                    fontFeatures: const [ui.FontFeature.tabularFigures()],
                    fontSize: 22,
                    letterSpacing: 1.0,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                // Detalles inferiores
                Row(
                  children: [
                    _MiniField(
                      label: userName,
                      value: '',
                      color: c.onPrimary.withValues(alpha: 0.95),
                      labelStyle: TextStyle(
                        color: c.onPrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    _MiniField(
                      label: t.expiryDate, //'Expiry Date',
                      value: expiryDate,
                      color: c.onPrimary,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  productLabel.toUpperCase(),
                  style: TextStyle(
                    color: c.onPrimary.withValues(alpha: 0.85),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formattedCardNumber(String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 16) return value;
    final chunks = <String>[];
    for (var i = 0; i < digits.length; i += 4) {
      chunks.add(digits.substring(i, i + 4));
    }
    return chunks.join('  ');
  }
}

class _CardChip extends StatelessWidget {
  const _CardChip({required this.c});
  final AppColors c;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 26,
      decoration: BoxDecoration(
        color: blendColors(c.onPrimary, Colors.black.withValues(alpha: 0.2)),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Center(
        child: Container(
          width: 18,
          height: 12,
          decoration: BoxDecoration(
            color: c.onPrimary.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
    );
  }
}

class _MastercardMark extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Marca simple con dos círculos intersectados
    return const SizedBox(
      width: 56,
      height: 24,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(left: 10, child: _Dot(color: Color(0xFFFF5F5A))),
          Positioned(right: 10, child: _Dot(color: Color(0xFFFFB84D))),
        ],
      ),
    );
  }
}

class _MiniField extends StatelessWidget {
  const _MiniField({
    required this.label,
    required this.value,
    required this.color,
    this.labelStyle,
  });

  final String label;
  final String value;
  final Color color;
  final TextStyle? labelStyle;

  @override
  Widget build(BuildContext context) {
    final defaultLabelStyle = TextStyle(
      color: color.withValues(alpha: 0.9),
      fontSize: 10,
      fontWeight: FontWeight.w600,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: labelStyle ?? defaultLabelStyle),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}

class _CircleBlob extends StatelessWidget {
  const _CircleBlob({required this.diameter, required this.color});

  final double diameter;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color});
  final Color color;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
