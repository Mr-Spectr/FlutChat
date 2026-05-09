import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:had_project/main.dart';

void main() {
  testWidgets('shows Firebase setup guidance', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: FirebaseSetupPage(error: 'demo'),
      ),
    );

    expect(find.text('Firebase setup is still needed'), findsOneWidget);
    expect(find.textContaining('Download android/app/google-services.json'), findsOneWidget);
  });
}
