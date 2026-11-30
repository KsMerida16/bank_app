import 'package:bank_app/features/dashboard/presentation/widgets/color_utils.dart';
import 'package:bank_app/theme/app_colors.dart';
import 'package:flutter/material.dart';

class TransactionTile extends StatelessWidget {
  const TransactionTile({
    super.key,
    required this.c,
    required this.leading,
    required this.title,
    required this.subtitle,
    required this.amountText,
    required this.amountColor,
  });

  final AppColors c;
  final Widget leading;
  final String title;
  final String subtitle;
  final String amountText;
  final Color amountColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          leading,
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: c.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (subtitle.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(color: c.textSecondary, fontSize: 12),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            amountText,
            style: TextStyle(color: amountColor, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class CircleBrand extends StatelessWidget {
  const CircleBrand({super.key, required this.c, required this.child});
  final AppColors c;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bg = blendColors(c.surface, Colors.white.withValues(alpha: 0.03));
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      child: Center(
        child: IconTheme(
          data: IconThemeData(color: c.textPrimary),
          child: child,
        ),
      ),
    );
  }
}

class DividerLine extends StatelessWidget {
  const DividerLine({super.key, required this.c});
  final AppColors c;

  @override
  Widget build(BuildContext context) {
    return Divider(height: 1, thickness: 1, color: c.divider);
  }
}
