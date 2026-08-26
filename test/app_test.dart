import 'package:authenticator/app.dart';
import 'package:authenticator/features/home/presentation/home_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('shows onboarding welcome by default', (tester) async {
    await tester.pumpWidget(const AuthenticatorApp());
    await tester.pumpAndSettle();

    expect(find.text('Authenticator app'), findsOneWidget);
    expect(
      find.text(
        'Powerful security for your accounts with two-factor authentication.',
      ),
      findsOneWidget,
    );
    expect(find.text('Continue'), findsOneWidget);
  });

  testWidgets('advances onboarding to pin setup', (tester) async {
    await tester.pumpWidget(const AuthenticatorApp());
    await tester.pumpAndSettle();

    await _tapVisibleText(tester, 'Continue');
    expect(find.text('Protect every account'), findsOneWidget);

    await _tapVisibleText(tester, 'Continue');
    expect(find.text('Make your account\nmore secure'), findsOneWidget);
    expect(find.text('Enter 6 digits to create a PIN'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
  });

  testWidgets('opens add-account sheet from home shell', (tester) async {
    await _pumpHomeShell(tester);

    expect(find.text('Add your first\naccount'), findsOneWidget);

    await _tapVisibleText(tester, 'Add new');

    expect(find.text('Scan QR code'), findsOneWidget);
    expect(find.text('Enter setup key'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
  });

  testWidgets('switches between passwords and settings tabs', (tester) async {
    await _pumpHomeShell(tester);

    await tester.tap(find.text('Passwords').first);
    await tester.pumpAndSettle();
    expect(find.text('Save passwords'), findsOneWidget);
    expect(
      find.text('Keep your accounts secure and easy to access.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Settings').first);
    await tester.pumpAndSettle();
    expect(find.text('Appearance'), findsOneWidget);
    expect(find.text('App password'), findsOneWidget);
  });
}

Future<void> _pumpHomeShell(WidgetTester tester) async {
  await tester.pumpWidget(
    MaterialApp(
      home: HomeShell(
        themeMode: ThemeMode.light,
        onThemeModeChanged: (_) async {},
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tapVisibleText(WidgetTester tester, String text) async {
  final finder = find.text(text).first;
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}
