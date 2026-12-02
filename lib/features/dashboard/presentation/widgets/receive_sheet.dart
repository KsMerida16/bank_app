import 'package:bank_app/features/accounts/domain/entities/account.dart';
import 'package:bank_app/l10n/app_localizations.dart';
import 'package:bank_app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Hoja inferior con los datos de la cuenta para recibir una transferencia.
Future<void> showReceiveSheet(
  BuildContext context, {
  required AppColors c,
  required String holderName,
  required List<Account> accounts,
}) {
  final t = AppLocalizations.of(context)!;

  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: c.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              t.receive,
              style: TextStyle(
                color: c.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              t.receiveHint,
              style: TextStyle(color: c.textMuted, fontSize: 13),
            ),
            const SizedBox(height: 16),
            if (accounts.isEmpty)
              Text(t.noAccounts, style: TextStyle(color: c.textMuted))
            else
              for (final account in accounts)
                _AccountRow(c: c, holderName: holderName, account: account),
          ],
        ),
      ),
    ),
  );
}

class _AccountRow extends StatelessWidget {
  const _AccountRow({
    required this.c,
    required this.holderName,
    required this.account,
  });

  final AppColors c;
  final String holderName;
  final Account account;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        account.accountNumber,
        style: TextStyle(color: c.textPrimary, fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        '${account.accountType} · $holderName',
        style: TextStyle(color: c.textMuted),
      ),
      trailing: IconButton(
        icon: Icon(Icons.copy_rounded, color: c.primary),
        tooltip: t.copy,
        onPressed: () async {
          final messenger = ScaffoldMessenger.of(context);
          final navigator = Navigator.of(context);
          await Clipboard.setData(ClipboardData(text: account.accountNumber));
          navigator.pop();
          messenger.showSnackBar(SnackBar(content: Text(t.copied)));
        },
      ),
    );
  }
}
