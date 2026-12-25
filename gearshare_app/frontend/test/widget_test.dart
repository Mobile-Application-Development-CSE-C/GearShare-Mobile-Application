import 'package:flutter_test/flutter_test.dart';

import 'package:gearshare/main.dart';

void main() {
  testWidgets('Landing screen shows GearShare', (WidgetTester tester) async {
    await tester.pumpWidget(const GearShareApp());
    expect(find.text('GearShare'), findsWidgets);
    expect(find.text('Get Started'), findsOneWidget);
  });
}
