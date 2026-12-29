import 'package:flutter_test/flutter_test.dart';
import 'package:moeentech_patient/main.dart';

void main() {
  testWidgets('Patient app loads', (tester) async {
    await tester.pumpWidget(const PatientApp());
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(PatientApp), findsOneWidget);
  });
}
