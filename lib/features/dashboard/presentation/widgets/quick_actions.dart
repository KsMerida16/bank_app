import 'package:bank_app/features/accounts/domain/entities/account.dart';
import 'package:bank_app/features/dashboard/presentation/widgets/receive_sheet.dart';
import 'package:bank_app/core/navigation/router.dart';
import 'package:bank_app/features/dashboard/presentation/state/dashboard_notifier.dart';
import 'package:bank_app/l10n/app_localizations.dart';
import 'package:bank_app/theme/app_colors.dart';
import 'package:bank_app/theme/colors_scope.dart';
import 'package:bank_app/theme/theme_helpers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class QuickActionsRow extends ConsumerWidget {
  const QuickActionsRow({
    super.key,
    required this.c,
    required this.holderName,
    required this.accounts,
  });

  final AppColors c;
  final String holderName;
  final List<Account> accounts;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _QuickAction(
          icon: Icons.north_east,
          label: t.sent,
          onTap: () => context.goNamed(Routes.transfer),
        ),
        _QuickAction(
          icon: Icons.south_west,
          label: t.receive,
          onTap: () => showReceiveSheet(
            context,
            c: c,
            holderName: holderName,
            accounts: accounts,
          ),
        ),
        _QuickAction(
          icon: Icons.support_agent,
          label: t.assistantTitle,
          onTap: () => context.goNamed(Routes.assistant),
        ),
        _QuickAction(
          icon: Icons.refresh_outlined,
          label: t.refresh,
          onTap: () =>
              ref.read(dashboardNotifierProvider.notifier).refreshDashboard(),
        ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({required this.icon, required this.label, this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColorsScope.of(context);
    final bg = cardFill(context);

    return Column(
      children: [
        InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: bg,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: c.shadow ?? Colors.black.withValues(alpha: 0.18),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(icon, color: c.textPrimary),
          ),
        ),
        const SizedBox(height: 8),
        Text(label, style: TextStyle(color: c.textSecondary, fontSize: 12)),
      ],
    );
  }
}
