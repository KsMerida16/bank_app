# Plan 009 — Notificaciones por acciones

- `core/notifications/action_notifications.dart`: `ActionNotifications` (bandeja + notificación local, tolerante a fallos) y proveedores `localNotifierProvider` (por defecto no hace nada) y `actionNotificationsProvider`. No importa `NotificationsService` ni el router: evita ciclos de importación.
- `core/notifications/notification_service.dart`: nuevo `showLocalNotification(title, body)` sobre el canal existente.
- `main.dart`: conecta `localNotifierProvider` con la instancia ya inicializada de `NotificationsService`.
- `core/utils/mask.dart`: `maskAccount` (últimos 4 dígitos).
- `features/transfers/presentation/helpers/transfer_notifications.dart`: `notifyTransferDone` con textos localizados.
- `transfer_view.dart` y `assistant_page.dart` llaman a `notifyTransferDone` al completar una transferencia.
- l10n es/en: `transferNotifTitle`, `transferNotifBody`, `transferNotifBodyFee`.
- Pruebas: `test/core/action_notifications_test.dart`.
