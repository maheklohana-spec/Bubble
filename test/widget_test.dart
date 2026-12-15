import 'package:bubble/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final size in [
    const Size(390, 844),
    const Size(320, 568),
    const Size(640, 320),
  ]) {
    testWidgets('Tour navigation at $size', (tester) async {
      final previousHandler = FlutterError.onError;
      FlutterError.onError = (details) {
        // Preserve the full layout diagnostic even when takeException is used.
        FlutterError.dumpErrorToConsole(details, forceReport: true);
        previousHandler?.call(details);
      };
      try {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = size;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(const BubbleApp());
        expect(find.text('A little space for your safety.'), findsOneWidget);
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();
        expect(find.text('Welcome to Bubble'), findsOneWidget);
        Future<void> press(String label) async {
          await tester.tap(find.text(label));
          await tester.pumpAndSettle();
        }

        await press('Explore Bubble');
        expect(find.text('NCII PROTECTION'), findsOneWidget);
        await tester.drag(find.byType(PageView), Offset(-size.width * 0.8, 0));
        await tester.pumpAndSettle();
        expect(find.text('TWINNING'), findsOneWidget);
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        expect(find.text('NCII PROTECTION'), findsOneWidget);
        await press('Next');
        await press('Next');
        expect(find.text('PHYSICAL SAFETY'), findsOneWidget);
        await press('Continue to account');
        expect(find.text('Welcome back'), findsOneWidget);
        expect(tester.takeException(), isNull);
      } finally {
        FlutterError.onError = previousHandler;
      }
    });
  }
}
