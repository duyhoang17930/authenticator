import 'package:authenticator/app.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows authenticator empty state by default', (tester) async {
    await tester.pumpWidget(const AuthenticatorApp());

    expect(find.text('Authenticator'), findsOneWidget);
    expect(find.text('Add your first\naccount'), findsOneWidget);
    expect(find.text('Accounts'), findsOneWidget);
    expect(find.text('Add new'), findsOneWidget);
  });

  testWidgets('opens add-account sheet from primary CTA', (tester) async {
    await tester.pumpWidget(const AuthenticatorApp());

    await tester.tap(find.text('Add new'));
    await tester.pumpAndSettle();

    expect(find.text('Scan QR code'), findsOneWidget);
    expect(find.text('Enter setup key'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
  });

  testWidgets('switches to placeholder tabs', (tester) async {
    await tester.pumpWidget(const AuthenticatorApp());

    await tester.tap(find.text('Passwords'));
    await tester.pumpAndSettle();
    expect(
      find.text('Password vault comes\nin the next slice.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Settings land\nin a follow-up slice.'), findsOneWidget);
  });
}
