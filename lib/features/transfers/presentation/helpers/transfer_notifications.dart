import 'package:bank_app/core/notifications/action_notifications.dart';
import 'package:bank_app/core/utils/mask.dart';
import 'package:bank_app/features/notifications/domain/entities/app_notification.dart';
import 'package:bank_app/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Notifica una transferencia realizada (bandeja + notificación local).
/// No incluye el nombre del destinatario ni el número completo de cuenta.
Future<void> notifyTransferDone(
  WidgetRef ref,
  AppLocalizations t, {
  required double amount,
  required String destination,
  required double fee,
}) {
  final account = maskAccount(destination);
  final value = amount.toStringAsFixed(2);
  // Los parámetros generados van en orden alfabético: (account, amount, fee).
  final message = fee > 0
      ? t.transferNotifBodyFee(account, value, fee.toStringAsFixed(2))
      : t.transferNotifBody(account, value);
  return ref
      .read(actionNotificationsProvider)
      .notify(
        title: t.transferNotifTitle,
        message: message,
        type: NotificationType.transfer,
      );
}
