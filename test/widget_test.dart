import 'package:flutter_test/flutter_test.dart';
import 'package:store_kh/main.dart';

void main() {
  testWidgets('StockKhApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const StockKhApp());
    expect(find.text('Stock Kh'), findsOneWidget);
  });
}
