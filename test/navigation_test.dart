import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:san3a/app.dart';
import 'package:san3a/core/routes/app_routes.dart';
import 'package:san3a/features/home/widgets/technician_card.dart';

Future<void> _bootHome(WidgetTester tester) async {
  await tester.pumpWidget(const San3aApp(initialRoute: AppRoutes.home));
  await tester.pumpAndSettle();
  expect(find.text('What needs fixing today?'), findsOneWidget);
}

void main() {
  testWidgets('technician → service details → create request flow works', (
    WidgetTester tester,
  ) async {
    await _bootHome(tester);

    final Finder technicianCard = find.descendant(
      of: find.byType(TechnicianCard),
      matching: find.text('Mahmoud Hassan'),
    );
    await tester.scrollUntilVisible(
      technicianCard,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(technicianCard);
    await tester.pumpAndSettle();

    expect(find.text('Overview'), findsOneWidget);

    final Finder serviceCard = find.text('Plumbing');
    await tester.scrollUntilVisible(
      serviceCard,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Request inspection'), findsOneWidget);

    await tester.tap(serviceCard);
    await tester.pumpAndSettle();

    expect(find.text('Service details'), findsOneWidget);
    expect(find.text('About this service'), findsOneWidget);
    expect(find.text('Request service'), findsOneWidget);

    await tester.tap(find.text('Request service'));
    await tester.pumpAndSettle();

    expect(find.text('AI Diagnosis & Request'), findsOneWidget);
    expect(find.text('Describe your problem'), findsOneWidget);
  });

  testWidgets('home categories filter the technician list', (
    WidgetTester tester,
  ) async {
    await _bootHome(tester);

    await tester.tap(find.text('See all'));
    await tester.pumpAndSettle();
    expect(find.text('All services'), findsOneWidget);

    await tester.tap(find.text('Electrical'));
    await tester.pumpAndSettle();

    expect(find.text('What needs fixing today?'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Karim Adel'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Karim Adel'), findsWidgets);
  });

  testWidgets('notifications screen opens from the home header', (
    WidgetTester tester,
  ) async {
    await _bootHome(tester);

    await tester.tap(find.byTooltip('Notifications'));
    await tester.pumpAndSettle();

    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('Technician on the way'), findsOneWidget);
  });
}
