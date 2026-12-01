import 'package:bank_app/core/logging/app_logger.dart';
import 'package:bank_app/features/notifications/domain/entities/app_notification.dart';
import 'package:bank_app/features/notifications/presentation/state/notifications_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef InboxAdder = void Function(AppNotification notification);
typedef LocalNotifier = Future<void> Function(String title, String body);

/// Avisa al usuario de una acción que él mismo realizó (por ejemplo, una
/// transferencia): la guarda en la bandeja de notificaciones de la app y
/// muestra una notificación local. Si la local falla, la bandeja igual queda
/// actualizada.
class ActionNotifications {
  ActionNotifications({
    required InboxAdder addToInbox,
    required LocalNotifier showLocal,
    DateTime Function()? clock,
  }) : _addToInbox = addToInbox,
       _showLocal = showLocal,
       _clock = clock ?? DateTime.now;

  final InboxAdder _addToInbox;
  final LocalNotifier _showLocal;
  final DateTime Function() _clock;

  Future<void> notify({
    required String title,
    required String message,
    NotificationType type = NotificationType.general,
  }) async {
    final now = _clock();
    _addToInbox(
      AppNotification(
        id: 'action-${now.microsecondsSinceEpoch}',
        title: title,
        message: message,
        receivedAt: now,
        type: type,
      ),
    );
    try {
      await _showLocal(title, message);
    } catch (e, st) {
      AppLogger.error('No se pudo mostrar la notificación local', e, st);
    }
  }
}

/// Cómo se muestra la notificación local. Por defecto no hace nada; `main.dart`
/// lo conecta con `NotificationsService`. Así este archivo no depende del
/// servicio ni del router (sin ciclos de importación) y en pruebas no toca
/// plugins nativos.
final localNotifierProvider = Provider<LocalNotifier>(
  (ref) => (title, body) async {},
);

final actionNotificationsProvider = Provider<ActionNotifications>((ref) {
  return ActionNotifications(
    addToInbox: (notification) => ref
        .read(notificationsNotifierProvider.notifier)
        .addNotification(notification),
    showLocal: ref.watch(localNotifierProvider),
  );
});
