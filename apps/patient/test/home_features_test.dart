import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moeentech_patient/l10n/app_localizations.dart';
import 'package:moeentech_patient/model/patient.dart';
import 'package:moeentech_patient/pages/patient_home.dart';
import 'package:toastification/toastification.dart';

Widget _app(Widget home) => ToastificationWrapper(
      child: MaterialApp(
        localizationsDelegates: const [],
        home: home,
      ),
    );

void main() {
  setUp(() => AppLocale.setLocale(const Locale('en')));

  testWidgets('landing tab is Awareness with forums, conferences, courses',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_app(PatientHome(patient: PatientDb.patients.first)));
    await tester.pump();

    expect(find.text('Diabetic foot awareness'), findsOneWidget);
    expect(find.text('Forums'), findsWidgets);
    expect(find.text('Conferences'), findsWidgets);
    expect(find.text('Courses'), findsWidgets);
    expect(find.byIcon(Icons.chat_bubble_outline), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Arabic renders too.
    AppLocale.setLocale(const Locale('ar'));
    await tester.pump();
    expect(find.text('التوعية بالقدم السكرية'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('scheduled sample visits are always in the future', () {
    final now = DateTime.now();
    final scheduled =
        PatientDb.appointments.where((a) => a.status == 'scheduled');
    expect(scheduled, isNotEmpty);
    for (final a in scheduled) {
      expect(a.date.isAfter(now), isTrue, reason: a.id);
    }
  });

  testWidgets('chat icon opens the request screen', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_app(PatientHome(patient: PatientDb.patients.first)));
    await tester.tap(find.byIcon(Icons.chat_bubble_outline));
    await tester.pumpAndSettle(const Duration(seconds: 1));

    // No server in tests -> offline state with retry, but the page must open.
    expect(find.text('Chat with my doctor'), findsWidgets);
    expect(find.text('Retry'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
