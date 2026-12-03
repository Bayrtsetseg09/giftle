import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/main.dart';

void main() {
  testWidgets('Giftly mobile shell shows 5 navigation tabs and hero branding', (
    tester,
  ) async {
    await tester.pumpWidget(const GiftlyApp());
    expect(find.text('GIFTLY · ЗӨВХӨН ТҮҮНД'), findsOneWidget);
    expect(find.text('Нүүр'), findsOneWidget);
    expect(find.text('Дэлгүүр'), findsOneWidget);
    expect(find.text('Бэлдэх'), findsOneWidget);
    expect(find.text('Сагс'), findsOneWidget);
    expect(find.text('Миний'), findsOneWidget);
  });
}
