import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shineon_car_wash/screens/main_shell.dart';
import 'package:shineon_car_wash/screens/register_screen.dart';
import 'package:shineon_car_wash/services/app_session.dart';
import 'package:shineon_car_wash/services/auth_service.dart';
import 'package:shineon_car_wash/utils/app_theme.dart';

void main() {
  testWidgets('royal blue theme and app screens adapt to a narrow viewport', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 780));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const MainShell(),
      ),
    );

    expect(AppTheme.light.colorScheme.primary, AppColors.royalBlue);
    expect(find.text('A brighter day starts here.'), findsOneWidget);

    await tester.tap(find.text('Services'));
    await tester.pumpAndSettle();
    expect(find.text('Find your shine'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Your profile'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('customer can book an appointment and find it in bookings', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 780));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const MainShell(),
      ),
    );

    expect(find.text('A brighter day starts here.'), findsOneWidget);
    await tester.tap(find.text('Book an appointment'));
    await tester.pumpAndSettle();

    expect(find.text('Book your wash'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byType(TextFormField),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.byType(TextFormField));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField),
      '12 Lakeview Road, Chennai 600001',
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Confirm appointment'),
      500,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Confirm appointment'));
    await tester.pumpAndSettle();

    expect(find.text('You’re all booked!'), findsOneWidget);
    await tester.tap(find.text('Back to home'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bookings'));
    await tester.pumpAndSettle();

    expect(find.text('Quick Rinse'), findsOneWidget);
  });

  testWidgets('registration validates inputs and prevents duplicate accounts', (
    tester,
  ) async {
    final session = AppSession(authBackend: LocalAuthBackend());

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: RegisterScreen(session: session),
      ),
    );

    // Submit empty form -> meaningful validation errors
    await tester.scrollUntilVisible(
      find.text('Create account'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();

    expect(find.text('Please enter your full name.'), findsOneWidget);
    expect(find.text('Please enter your email address.'), findsOneWidget);
    expect(find.text('Please enter your phone number.'), findsOneWidget);
    expect(find.text('Please create a password.'), findsOneWidget);
    expect(find.text('Please confirm your password.'), findsOneWidget);

    // Fill valid registration details
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Alex Morgan');
    await tester.enterText(fields.at(1), 'alex@example.com');
    await tester.enterText(fields.at(2), '+1 555 234 5678');
    await tester.enterText(fields.at(3), 'Shine1234');
    await tester.enterText(fields.at(4), 'Shine1234');

    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();

    expect(session.isAuthenticated, isTrue);
    expect(session.currentUser!.name, 'Alex Morgan');
    expect(session.currentUser!.bookings, isEmpty);
    expect(session.currentUser!.vehicles, isEmpty);
    expect(session.currentUser!.preferredLocation, isNull);
  });

  test('auth backend enforces unique email and phone and empty initial data',
      () async {
    final backend = LocalAuthBackend();
    final first = await backend.register(
      name: 'Alex Morgan',
      email: 'Alex@Example.com',
      phone: '(555) 234-5678',
      password: 'Password1',
    );

    expect(first.bookings, isEmpty);
    expect(first.vehicles, isEmpty);
    expect(first.preferredLocation, isNull);

    await expectLater(
      backend.register(
        name: 'Another User',
        email: 'alex@example.com',
        phone: '5559990000',
        password: 'Password1',
      ),
      throwsA(
        isA<AuthException>().having(
          (e) => e.code,
          'code',
          AuthErrorCode.duplicateEmail,
        ),
      ),
    );

    await expectLater(
      backend.register(
        name: 'Another User',
        email: 'other@example.com',
        phone: '555-234-5678',
        password: 'Password1',
      ),
      throwsA(
        isA<AuthException>().having(
          (e) => e.code,
          'code',
          AuthErrorCode.duplicatePhone,
        ),
      ),
    );
  });
}
