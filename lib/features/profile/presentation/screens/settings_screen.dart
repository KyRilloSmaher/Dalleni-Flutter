import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/app/app_entry_controller.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/localization/localization_service.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/widgets/async_view.dart';
import '../../../account/presentation/screens/change_password_screen.dart';
import '../../../notifications/presentation/screens/notifications_screen.dart';
import '../../../support/info_screens.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final locale = ref.watch(localizationControllerProvider);
    final themeMode = ref.watch(themeControllerProvider);
    String t(String key) => l10n.translate(key);

    void open(Widget screen) =>
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));

    Widget tile(IconData icon, String key, Widget screen) => ListTile(
      leading: Icon(icon),
      title: Text(t(key)),
      subtitle: Text(t('${key}Desc')),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () => open(screen),
    );

    Widget section(String key, List<Widget> children) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(8, 16, 8, 8),
          child: Text(t(key), style: Theme.of(context).textTheme.titleSmall),
        ),
        Card(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: Column(children: children),
        ),
      ],
    );

    Widget choice<T>(
      IconData icon,
      String key,
      T selected,
      Map<T, String> options,
      ValueChanged<T> onChanged,
    ) => Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon),
              const SizedBox(width: 16),
              Text(t(key), style: Theme.of(context).textTheme.titleMedium),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final entry in options.entries)
                ChoiceChip(
                  label: Text(t(entry.value)),
                  selected: entry.key == selected,
                  onSelected: (_) => onChanged(entry.key),
                ),
            ],
          ),
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(t('settingsTitle'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          section('settingsSystemConfig', [
            tile(
              Icons.security_rounded,
              'settingsSecurity',
              const ChangePasswordScreen(),
            ),
            tile(
              Icons.notifications_none_rounded,
              'settingsNotifications',
              const NotificationsScreen(),
            ),
          ]),
          section('settingsAppearance', [
            choice<String>(
              Icons.language_rounded,
              'settingsLanguage',
              locale.languageCode,
              const {'en': 'languageEnglish', 'ar': 'languageArabic'},
              (code) => ref
                  .read(localizationControllerProvider.notifier)
                  .setLocale(Locale(code)),
            ),
            choice<ThemeMode>(
              Icons.dark_mode_outlined,
              'settingsTheme',
              themeMode,
              const {
                ThemeMode.system: 'themeSystem',
                ThemeMode.light: 'themeLight',
                ThemeMode.dark: 'themeDark',
              },
              ref.read(themeControllerProvider.notifier).setThemeMode,
            ),
          ]),
          section('settingsHelpPrivacy', [
            tile(
              Icons.help_outline_rounded,
              'settingsHelp',
              const HelpScreen(),
            ),
            tile(
              Icons.privacy_tip_outlined,
              'settingsPrivacy',
              const PrivacyScreen(),
            ),
          ]),
          const SizedBox(height: 32),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
              minimumSize: const Size.fromHeight(52),
            ),
            icon: const Icon(Icons.logout_rounded),
            label: Text(t('settingsLogout')),
            onPressed: () async {
              if (!await confirmDialog(context, 'confirmLogout')) return;
              if (!context.mounted) return;
              final entry = ref.read(appEntryControllerProvider.notifier);
              // Pushed screens would otherwise stay on top of the login.
              Navigator.of(context).popUntil((route) => route.isFirst);
              await entry.logout();
            },
          ),
        ],
      ),
    );
  }
}
