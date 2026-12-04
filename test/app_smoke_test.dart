import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:san3a/app.dart';
import 'package:san3a/core/routes/app_routes.dart';

void main() {
  testWidgets('SAN3A boots to Login and navigates through MainShell tabs', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const San3aApp(initialRoute: AppRoutes.login));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Customer Demo'), findsOneWidget);

    await tester.tap(find.text('Customer Demo'));
    await tester.pump();
    await tester.tap(find.text('Log In'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(find.text('What needs fixing today?'), findsOneWidget);
    expect(find.text('Bookings'), findsOneWidget);
    expect(find.text('Chat'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);

    await tester.tap(find.text('Bookings'));
    await tester.pumpAndSettle();
    expect(find.text('My Bookings'), findsOneWidget);

    await tester.tap(find.text('Chat'));
    await tester.pumpAndSettle();
    expect(find.text('Messages'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Edit profile'), findsOneWidget);
  });
}
