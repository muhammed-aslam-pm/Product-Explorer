import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:product_explorer/features/products/presentation/widgets/error_view.dart';

void main() {
  testWidgets('ErrorView displays message and triggers onRetry when tapped',
      (WidgetTester tester) async {
    var retried = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ErrorView(
            message: 'Network error',
            onRetry: () => retried++,
          ),
        ),
      ),
    );

    expect(find.text('Network error'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pump();

    expect(retried, 1);
  });
}
