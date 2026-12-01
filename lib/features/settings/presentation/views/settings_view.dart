import 'package:bank_app/core/navigation/router.dart';
import 'package:bank_app/features/settings/presentation/state/theme_mode_provider.dart';
import 'package:bank_app/l10n/app_localizations.dart';
import 'package:bank_app/theme/theme_helpers.dart';
import 'package:bank_app/theme/colors_scope.dart';
import 'package:bank_app/widgets/bottom_nav.dart';
import 'package:bank_app/widgets/custom_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bank_app/features/settings/presentation/state/language_provider.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  Widget sectionTitle(String title) {
    final c = AppColorsScope.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Text(
        title,
        style: TextStyle(
          color: c.textSecondary,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget settingsItem(
    BuildContext context,
    String title, {
    String? trailing,
    String? routeName,
  }) {
    final c = AppColorsScope.of(context);
    return ListTile(
      title: Text(title, style: TextStyle(color: c.textPrimary)),
      trailing: trailing != null
          ? Text(trailing, style: TextStyle(color: c.textSecondary))
          : Icon(Icons.arrow_forward_ios, size: 16, color: c.textSecondary),
      onTap: () {
        if (routeName != null) {
          context.pushNamed(routeName);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColorsScope.of(context);
    final t = AppLocalizations.of(context)!;
    final bg = cardFill(context);
    final themeMode = ref.watch(themeModeProvider);
    final currentThemeLabel = switch (themeMode) {
      ThemeMode.light => t.themeLight,
      ThemeMode.dark => t.themeDark,
      ThemeMode.system => t.themeSystem,
    };
    final languageState = ref.watch(languageNotifierProvider);
    final currentLanguageLabel = languageState.locale.languageCode == 'es'
        ? t.spanish
        : t.english;

    return Scaffold(
      backgroundColor: c.background,
      appBar: CustomAppBar(title: t.settings),
      body: ListView(
        children: [
          sectionTitle(t.general),

          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: bg, //const Color(0xFF1A1F38),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(
              children: [
                settingsItem(
                  context,
                  t.language,
                  trailing: currentLanguageLabel,
                  routeName: Routes.language,
                ),

                Divider(color: c.divider),

                settingsItem(context, t.myProfile, routeName: Routes.profile),

                Divider(color: c.divider),

                settingsItem(context, t.contactus, routeName: Routes.contact),
              ],
            ),
          ),

          const SizedBox(height: 20),
          sectionTitle(t.security),

          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: bg, //const Color(0xFF1A1F38),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(
              children: [
                settingsItem(
                  context,
                  t.changePassword,
                  routeName: Routes.changePassword,
                ),

                Divider(color: c.divider),

                settingsItem(
                  context,
                  t.privatePolicy,
                  routeName: Routes.privacy,
                ),

                Divider(color: c.divider),

                settingsItem(
                  context,
                  t.theme,
                  trailing: currentThemeLabel,
                  routeName: Routes.theme,
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: const BottomNav(currentIndex: 1),
    );
  }
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(t.myProfile)),
      body: Center(child: Text(t.profilePage)),
    );
  }
}

class ContactPage extends StatelessWidget {
  const ContactPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(t.contactus)),
      body: Center(child: Text(t.contactPage)),
    );
  }
}

class ChangePasswordPage extends StatelessWidget {
  const ChangePasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(t.changePassword)),
      body: Center(child: Text(t.changePassword)),
    );
  }
}

class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(t.privatePolicy)),
      body: Center(child: Text(t.privatePolicy)),
    );
  }
}
