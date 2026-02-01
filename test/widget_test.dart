// Basic Flutter widget test for Pazarbasilar Mobile App

import 'package:flutter_test/flutter_test.dart';
import 'package:pazarbasilar_mobil/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const PazarbasilarApp());

    // Verify that the app starts (login screen should show)
    await tester.pumpAndSettle();
    
    // App should render without errors
    expect(find.byType(PazarbasilarApp), findsOneWidget);
  });
}
