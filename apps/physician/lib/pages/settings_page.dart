import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../themes.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: AppLocale.locale,
      builder: (context, _, _) {
    final s = S.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.settings)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            s.language,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Card(
            elevation: 1,
            child: ValueListenableBuilder<Locale>(
              valueListenable: AppLocale.locale,
              builder: (context, locale, _) {
                final isEn = locale.languageCode == 'en';
                return ListTile(
                  title: Text(isEn ? s.english : s.arabic),
                  trailing: Text(
                    isEn ? 'EN' : 'ع',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  onTap: () => AppLocale.setLocale(
                    Locale(isEn ? 'ar' : 'en'),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 24),
          Text(
            s.appearance,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Card(
            elevation: 1,
            child: ValueListenableBuilder<ThemeMode>(
              valueListenable: AppTheme.themeMode,
              builder: (context, mode, _) {
                final isDark = mode == ThemeMode.dark;
                return ListTile(
                  title: Text(isDark ? s.dark : s.light),
                  trailing: Icon(isDark ? Icons.dark_mode : Icons.light_mode),
                  onTap: AppTheme.toggleTheme,
                );
              },
            ),
          ),
          const SizedBox(height: 24),
          Text(
            s.about,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(s.appName),
            subtitle: Text(s.aboutSubtitle),
          ),
        ],
      ),
    );
      },
    );
  }
}
