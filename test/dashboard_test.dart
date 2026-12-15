import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bubble/features/dashboard/presentation/dashboard_screen.dart';
import 'package:bubble/features/safety/repositories/safety_repository.dart';
import 'package:bubble/features/protection/protection_screen.dart';

void main() {
  test('SMS drafts cannot inject recipients', () {
    expect(
      () => SosService.draft('+123456789,123456789', 'hi'),
      throwsFormatException,
    );
    expect(
      SosService.draft('+123456789', 'a & b').queryParameters['body'],
      'a & b',
    );
  });
  for (final width in [320.0, 390.0]) {
    testWidgets('Guest routes at $width', (tester) async {
      final previousHandler = FlutterError.onError;
      FlutterError.onError = (details) {
        // Preserve the full layout diagnostic even when takeException is used.
        FlutterError.dumpErrorToConsole(details, forceReport: true);
        previousHandler?.call(details);
      };
      try {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width, 660);
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          const MaterialApp(home: DashboardScreen(name: 'Rose')),
        );
        expect(find.text('Hello, Rose'), findsOneWidget);
        expect(find.text('Happy Thoughts'), findsOneWidget);
        Future<void> tap(String label) async {
          final item = find.text(label);
          await tester.ensureVisible(item);
          await tester.pumpAndSettle();
          await tester.tap(item);
          await tester.pumpAndSettle();
        }

        for (final entry in {
          'Options': 'Emergency options',
          'Twinning': 'Twin connections',
          'Walk With Me': 'Device timer',
          'Trusted Contacts': 'Save contact',
          'Fake Call': 'Simulated incoming call',
          'NCII Protection': 'Private incident notes',
        }.entries) {
          await tap(entry.key);
          if (entry.key == 'NCII Protection') {
            final protection = find.byType(ProtectionScreen);
            expect(protection, findsOneWidget);
            await tester.scrollUntilVisible(
              find.text(entry.value),
              180,
              scrollable: find.descendant(
                of: protection,
                matching: find.byType(Scrollable),
              ),
            );
            await tester.pumpAndSettle();
          }
          expect(find.text(entry.value), findsOneWidget);
          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();
        }
        await tap('Resources');
        expect(find.text('StopNCII.org'), findsOneWidget);
        await tap('Profile');
        expect(find.text('Rose'), findsOneWidget);
        await tap('Home');
        expect(find.text('Hello, Rose'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      } finally {
        FlutterError.onError = previousHandler;
      }
    });
  }
}
