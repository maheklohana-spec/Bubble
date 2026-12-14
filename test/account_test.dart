import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bubble/features/auth/presentation/account_screen.dart';

void main() {
  testWidgets('Preview validates locally and opens profile', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: AccountScreen(step: AccountStep.signup)),
    );
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'rose@example.org');
    await tester.enterText(fields.at(1), 'sample123');
    await tester.enterText(fields.at(2), 'other');
    await tester.tap(find.text('Preview profile setup'));
    await tester.pumpAndSettle();
    expect(find.text('Passwords must match.'), findsOneWidget);
    await tester.enterText(fields.at(2), 'sample123');
    await tester.tap(find.text('Preview profile setup'));
    await tester.pumpAndSettle();
    expect(find.text('Your profile'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), 'Rose');
    await tester.tap(find.text('Check display name'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Hello, Rose!'), findsOneWidget);
  });
}
