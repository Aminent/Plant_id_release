// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_core/firebase_core.dart';
import '../lib/main.dart';
import 'firebase_mock.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    setupFirebaseMocks();
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: 'test-api-key',
        appId: 'test-app-id',
        messagingSenderId: 'test-sender-id',
        projectId: 'test-project',
      ),
    );
  });

  group('App Widget Tests', () {
    testWidgets('App starts with splash screen', (WidgetTester tester) async {
      // Build our app and trigger a frame
      await tester.pumpWidget(MyInitialApp());
      await tester.pump();

      // Verify that splash screen elements are shown
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('Theme mode switcher works', (WidgetTester tester) async {
      // Build our app and trigger a frame
      await tester.pumpWidget(MyInitialApp());
      await tester.pump();

      // Initially should be in light mode
      expect(themeNotifier.value, equals(ThemeMode.light));

      // Change theme notifier value
      themeNotifier.value = ThemeMode.dark;
      await tester.pump();

      // Should now be in dark mode
      expect(themeNotifier.value, equals(ThemeMode.dark));
    });

    testWidgets('App has proper title', (WidgetTester tester) async {
      await tester.pumpWidget(MyInitialApp());
      await tester.pump();
      
      expect(find.text('Identification des plantes et insectes'), findsOneWidget);
    });
  });
}
