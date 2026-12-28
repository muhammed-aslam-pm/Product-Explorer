import 'package:flutter_test/flutter_test.dart';
import 'package:product_explorer/main.dart';

void main() {
  testWidgets('ProductExplorerApp renders title', (WidgetTester tester) async {
    await tester.pumpWidget(const ProductExplorerApp());

    expect(find.text('Product Explorer'), findsAtLeastNWidgets(1));
  });
}
