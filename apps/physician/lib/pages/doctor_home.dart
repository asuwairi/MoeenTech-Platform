import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../model/user.dart';
import '../widgets/brand_logo.dart';
import 'chats_page.dart';
import 'health_check_page.dart';
import 'login_page.dart';
import 'records_page.dart';
import 'results_page.dart';
import 'settings_page.dart';

class DoctorHome extends StatefulWidget {
  final User doctor;
  const DoctorHome({super.key, required this.doctor});

  @override
  State<DoctorHome> createState() => _DoctorHomeState();
}

class _DoctorHomeState extends State<DoctorHome> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: AppLocale.locale,
      builder: (context, locale, _) {
        final s = S.of(context);
        final lang = locale.languageCode;
        return Scaffold(
          appBar: AppBar(
            title: Row(
              children: [
                const BrandAppIcon(size: 28),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    s.doctorApp,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: s.settings,
                icon: const Icon(Icons.settings),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SettingsPage()),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.logout),
                onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                  (route) => false,
                ),
              ),
            ],
          ),
          body: IndexedStack(
            index: _tab,
            children: [
              HealthCheckPage(
                key: ValueKey('check-$lang'),
                doctor: widget.doctor,
              ),
              ResultsPage(
                key: ValueKey('results-$lang'),
                doctor: widget.doctor,
              ),
              RecordsPage(
                key: ValueKey('records-$lang'),
                doctor: widget.doctor,
              ),
              ChatsPage(
                key: ValueKey('chats-$lang'),
                doctor: widget.doctor,
              ),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _tab,
            onDestinationSelected: (i) => setState(() => _tab = i),
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.camera_alt_outlined),
                selectedIcon: const Icon(Icons.camera_alt),
                label: s.check,
              ),
              NavigationDestination(
                icon: const Icon(Icons.insights_outlined),
                selectedIcon: const Icon(Icons.insights),
                label: s.results,
              ),
              NavigationDestination(
                icon: const Icon(Icons.history),
                selectedIcon: const Icon(Icons.history),
                label: s.records,
              ),
              NavigationDestination(
                icon: const Icon(Icons.chat_bubble_outline),
                selectedIcon: const Icon(Icons.chat_bubble),
                label: s.chats,
              ),
            ],
          ),
        );
      },
    );
  }
}
