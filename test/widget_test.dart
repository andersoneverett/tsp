import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tsp_platform/main.dart';

void main() {
  testWidgets('Auth gate launches Demo Mode for Youth Member', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(const TspApp());
    await tester.pumpAndSettle();

    expect(find.text('Teen Service Project'), findsOneWidget);
    expect(
      find.text('Launch Demo as Youth Member (16–24)'),
      findsOneWidget,
    );

    await tester.tap(find.text('Launch Demo as Youth Member (16–24)'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Hey Maya'), findsOneWidget);
  });
}
