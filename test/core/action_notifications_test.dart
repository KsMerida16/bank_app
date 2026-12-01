import 'package:bank_app/core/notifications/action_notifications.dart';
import 'package:bank_app/features/notifications/domain/entities/app_notification.dart';
import 'package:bank_app/core/utils/mask.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ActionNotifications', () {
    test('guarda en la bandeja y muestra la notificación local', () async {
      final inbox = <AppNotification>[];
      final shown = <String>[];
      final notifications = ActionNotifications(
        addToInbox: inbox.add,
        showLocal: (title, body) async => shown.add('$title|$body'),
        clock: () => DateTime(2026, 11, 30, 10),
      );

      await notifications.notify(
        title: 'Transferencia realizada',
        message: 'Enviaste Q 100.00 a la cuenta ***1112.',
        type: NotificationType.transfer,
      );

      expect(inbox, hasLength(1));
      expect(inbox.single.title, 'Transferencia realizada');
      expect(inbox.single.type, NotificationType.transfer);
      expect(inbox.single.isRead, isFalse);
      expect(shown, [
        'Transferencia realizada|Enviaste Q 100.00 a la cuenta ***1112.',
      ]);
    });

    test(
      'si la notificación local falla, la bandeja igual se actualiza',
      () async {
        final inbox = <AppNotification>[];
        final notifications = ActionNotifications(
          addToInbox: inbox.add,
          showLocal: (_, _) async => throw Exception('sin permiso'),
        );

        await notifications.notify(title: 'T', message: 'M');

        expect(inbox, hasLength(1));
      },
    );
  });

  group('maskAccount', () {
    test('muestra solo los últimos 4 dígitos', () {
      expect(maskAccount('10100001112'), '***1112');
      expect(maskAccount(' 20100002223 '), '***2223');
    });

    test('no enmascara valores muy cortos', () {
      expect(maskAccount('123'), '123');
    });
  });
}
