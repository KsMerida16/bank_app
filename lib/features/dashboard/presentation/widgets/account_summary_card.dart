import 'dart:ui' as ui show FontFeature;
import 'package:bank_app/features/accounts/domain/entities/account.dart';
import 'package:bank_app/features/dashboard/presentation/widgets/color_utils.dart';
import 'package:bank_app/theme/app_colors.dart';
import 'package:bank_app/theme/theme_helpers.dart';
import 'package:flutter/material.dart';

class AccountSummaryCard extends StatelessWidget {
  const AccountSummaryCard({
    super.key,
    required this.c,
    required this.userName,
    required this.account,
  });

  final AppColors c;
  final String userName;
  final Account account;

  @override
  Widget build(BuildContext context) {
    final surface = blendColors(
      c.surface,
      Colors.white.withValues(alpha: 0.02),
    );
    final isLight = Theme.of(context).brightness == Brightness.light;
    final darkGradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        blendColors(c.surface, c.primary.withValues(alpha: 0.38)),
        blendColors(c.primary, surface).withValues(alpha: 0.92),
      ],
    );
    final gradient = isLight ? opaqueProductGradient(c) : darkGradient;

    return Container(
      height: 190,
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'Cuenta',
                    style: TextStyle(
                      color: c.onPrimary,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const Spacer(),
                Icon(
                  Icons.account_balance_rounded,
                  color: c.onPrimary.withValues(alpha: 0.92),
                ),
              ],
            ),
            const Spacer(),
            Text(
              account.accountType.toUpperCase(),
              style: TextStyle(
                color: c.onPrimary.withValues(alpha: 0.82),
                fontSize: 11,
                letterSpacing: 0.9,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '\$ ${account.accountBalance.toStringAsFixed(2)}',
              style: TextStyle(
                color: c.onPrimary,
                fontSize: 26,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _formatAccountNumber(account.accountNumber),
              style: TextStyle(
                color: c.onPrimary,
                fontFeatures: const [ui.FontFeature.tabularFigures()],
                fontSize: 17,
                letterSpacing: 0.6,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        userName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: c.onPrimary,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        'Titular',
                        style: TextStyle(
                          color: c.onPrimary.withValues(alpha: 0.78),
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Producto',
                        style: TextStyle(
                          color: c.onPrimary.withValues(alpha: 0.78),
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        account.accountType,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.end,
                        style: TextStyle(
                          color: c.onPrimary,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatAccountNumber(String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 10) return value;
    final visible = digits.substring(digits.length - 10);
    return '${visible.substring(0, 4)} ${visible.substring(4)}';
  }
}
