import 'package:flutter_test/flutter_test.dart';

import 'package:itqan/main.dart';

void main() {
  testWidgets('ItqanApp renders app name', (WidgetTester tester) async {
    await tester.pumpWidget(const ItqanApp());

    expect(find.textContaining('إِتْقَان'), findsOneWidget);
  });
}
