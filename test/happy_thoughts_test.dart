import 'package:bubble/features/dashboard/presentation/happy_thoughts_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Thought changes by calendar day, not time of day', () {
    expect(
      thoughtForDate(DateTime(2026, 12, 15, 1)),
      thoughtForDate(DateTime(2026, 12, 15, 23)),
    );
    expect(
      thoughtForDate(DateTime(2026, 12, 15)),
      isNot(thoughtForDate(DateTime(2026, 12, 16))),
    );
    expect(happyThoughts.toSet().length, happyThoughts.length);
  });

  testWidgets('Daily card renders on a narrow screen', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: HappyThoughtsCard()),
    ));
    expect(find.text('Happy Thoughts'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
