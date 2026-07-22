import 'package:flutter/material.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';
import '../l10n/app_localizations.dart';
import '../model/user.dart';
import '../widgets/brand_logo.dart';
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
  late PersistentTabController _controller;

  @override
  void initState() {
    super.initState();
    _controller = PersistentTabController(initialIndex: 0);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final scheme = Theme.of(context).colorScheme;

    final screens = [
      HealthCheckPage(doctor: widget.doctor),
      ResultsPage(doctor: widget.doctor),
      RecordsPage(doctor: widget.doctor),
    ];

    final items = [
      PersistentBottomNavBarItem(
        icon: const Icon(Icons.camera_alt),
        title: s.check,
        activeColorPrimary: scheme.primary,
        inactiveColorPrimary: scheme.onSurfaceVariant,
      ),
      PersistentBottomNavBarItem(
        icon: const Icon(Icons.insights),
        title: s.results,
        activeColorPrimary: scheme.primary,
        inactiveColorPrimary: scheme.onSurfaceVariant,
      ),
      PersistentBottomNavBarItem(
        icon: const Icon(Icons.history),
        title: s.records,
        activeColorPrimary: scheme.primary,
        inactiveColorPrimary: scheme.onSurfaceVariant,
      ),
    ];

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
      body: PersistentTabView(
        context,
        controller: _controller,
        screens: screens,
        items: items,
        confineToSafeArea: true,
        backgroundColor: scheme.surface,
        handleAndroidBackButtonPress: true,
        resizeToAvoidBottomInset: true,
        stateManagement: true,
        navBarHeight: kBottomNavigationBarHeight,
        decoration: NavBarDecoration(
          borderRadius: BorderRadius.circular(12),
          colorBehindNavBar: scheme.surface,
        ),
        navBarStyle: NavBarStyle.style9,
      ),
    );
  }
}
