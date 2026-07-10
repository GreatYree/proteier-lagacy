import 'package:flutter_test/flutter_test.dart';

import 'package:proteier/main.dart';

void main() {
  testWidgets('Intro screen renders hero headline', (WidgetTester tester) async {
    await tester.pumpWidget(const ProteierApp());

    expect(find.text('Wet-Dry lab Integrated'), findsOneWidget);
    expect(find.text('Drug discovery Pipeline Platform'), findsOneWidget);
    expect(find.text('PROTEIER'), findsWidgets);
  });
}
