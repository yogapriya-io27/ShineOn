import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shineon_car_wash/app/shineon_app.dart';
import 'package:shineon_car_wash/utils/app_theme.dart';

void main() {
  testWidgets('royal blue theme and app screens adapt to a narrow viewport', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 780));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const ShineOnApp());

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

    await tester.pumpWidget(const ShineOnApp());

    expect(find.text('A brighter day starts here.'), findsOneWidget);
    await tester.tap(find.text('Book an appointment'));
    await tester.pumpAndSettle();

    expect(find.text('Book your wash'), findsOneWidget);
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
}
