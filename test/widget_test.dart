import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:invoice_crafter/app.dart';

void main() {
  testWidgets('HomeScreen builds without crashing', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const InvoiceCraftApp());

    // Verify that the HomeScreen is displayed.
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('InvoiceListScreen builds without crashing', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const InvoiceCraftApp());

    // Tap the "Invoices" button.
    await tester.tap(find.byIcon(Icons.list_alt));
    await tester.pumpAndSettle();

    // Verify that the InvoiceListScreen is displayed.
    expect(find.byType(InvoiceListScreen), findsOneWidget);
  });
}
