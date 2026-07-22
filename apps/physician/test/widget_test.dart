import 'package:flutter_test/flutter_test.dart';
import 'package:toastification/toastification.dart';
import 'package:moeentech_physician/main.dart';

void main() {
  testWidgets('App launches splash', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ToastificationWrapper(child: MoeentechApp()),
    );
    expect(find.text('Health Monitoring'), findsOneWidget);
  });
}
