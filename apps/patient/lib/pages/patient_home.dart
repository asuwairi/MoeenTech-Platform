import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../model/patient.dart';
import '../widgets/brand_logo.dart';
import 'appointments_page.dart';
import 'awareness_page.dart';
import 'chat_page.dart';
import 'photo_page.dart';
import 'profile_page.dart';
import 'updates_page.dart';

class PatientHome extends StatefulWidget {
  final Patient patient;
  const PatientHome({super.key, required this.patient});

  @override
  State<PatientHome> createState() => _PatientHomeState();
}

class _PatientHomeState extends State<PatientHome> {
  // Awareness is the landing tab; Home is next to it.
  int _tab = 0;

  void _openChat() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ChatPage(patient: widget.patient)),
    );
  }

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
                const BrandAppIcon(size: 26),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(s.patientApp, overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: s.chatWithDoctor,
                icon: const Icon(Icons.chat_bubble_outline),
                onPressed: _openChat,
              ),
            ],
          ),
          body: IndexedStack(
            index: _tab,
            children: [
              AwarenessPage(key: ValueKey('aware-$lang')),
              UpdatesPage(
                key: ValueKey('home-$lang'),
                patient: widget.patient,
                onSendPhoto: () => setState(() => _tab = 2),
                onOpenVisits: () => setState(() => _tab = 3),
                onOpenMe: () => setState(() => _tab = 4),
                onOpenChat: _openChat,
              ),
              PhotoPage(
                key: ValueKey('photo-$lang'),
                patient: widget.patient,
              ),
              AppointmentsPage(
                key: ValueKey('appt-$lang'),
                patient: widget.patient,
              ),
              ProfilePage(
                key: ValueKey('me-$lang'),
                patient: widget.patient,
              ),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _tab,
            onDestinationSelected: (i) => setState(() => _tab = i),
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.menu_book_outlined),
                selectedIcon: const Icon(Icons.menu_book),
                label: s.awareness,
              ),
              NavigationDestination(
                icon: const Icon(Icons.home_outlined),
                selectedIcon: const Icon(Icons.home),
                label: s.home,
              ),
              NavigationDestination(
                icon: const Icon(Icons.photo_camera_outlined),
                selectedIcon: const Icon(Icons.photo_camera),
                label: s.photoTab,
              ),
              NavigationDestination(
                icon: const Icon(Icons.event_outlined),
                selectedIcon: const Icon(Icons.event),
                label: s.myVisits,
              ),
              NavigationDestination(
                icon: const Icon(Icons.person_outline),
                selectedIcon: const Icon(Icons.person),
                label: s.me,
              ),
            ],
          ),
        );
      },
    );
  }
}
