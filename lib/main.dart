import 'dart:async';

import 'package:bank_app/core/environment/env.dart';
import 'package:bank_app/core/logging/app_logger.dart';
import 'package:bank_app/core/navigation/router.dart';
import 'package:bank_app/core/notifications/action_notifications.dart';
import 'package:bank_app/core/notifications/notification_service.dart';
import 'package:bank_app/core/utils/local_storage.dart';
import 'package:bank_app/features/settings/presentation/state/language_provider.dart';
import 'package:bank_app/features/settings/presentation/state/theme_mode_provider.dart';
import 'package:bank_app/firebase_options.dart';
import 'package:bank_app/l10n/app_localizations.dart';
import 'package:bank_app/theme/app_theme.dart';
import 'package:bank_app/theme/colors_scope.dart';
import 'package:bank_app/theme/dark_colors.dart';
import 'package:bank_app/theme/light_colors.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bank_app/core/environment/emulators.dart';

final _notificationsService = NotificationsService();

Future<void> _initFirebase() async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await connectToEmulators();
}

Future<void> runProject() async {
  final startup = Stopwatch()..start();
  WidgetsFlutterBinding.ensureInitialized();

  await Future.wait([_initFirebase(), Env.initialize(), LocalStorage().init()]);

  final container = ProviderContainer(
    overrides: [
      localNotifierProvider.overrideWithValue(
        (title, body) => _notificationsService.showLocalNotification(
          title: title,
          body: body,
        ),
      ),
    ],
  );

  runApp(UncontrolledProviderScope(container: container, child: const MyApp()));
  AppLogger.info('Arranque hasta runApp: ${startup.elapsedMilliseconds} ms');

  unawaited(_notificationsService.init(container));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final light = LightColors();
    final dark = DarkColors();

    final router = ref.watch(goRouterProvider);
    final language = ref.watch(languageNotifierProvider);
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,

      themeMode: themeMode,

      theme: buildTheme(light, brightness: Brightness.light),

      darkTheme: buildTheme(dark, brightness: Brightness.dark),

      routerConfig: router,

      builder: (context, child) {
        final brightness = resolveBrightness(
          themeMode,
          MediaQuery.platformBrightnessOf(context),
        );
        return AppColorsScope(
          colors: brightness == Brightness.dark ? dark : light,
          child: child ?? const SizedBox(),
        );
      },

      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],

      locale: language.locale,

      supportedLocales: const [Locale('en'), Locale('es')],
    );
  }
}
