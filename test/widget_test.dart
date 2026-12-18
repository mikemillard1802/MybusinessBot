import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../lib/main.dart';

void main() {
  testWidgets('welcome shows, validator link exists, Y opens the interview',
      (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    expect(find.textContaining('Shall we begin'), findsOneWidget);
    expect(find.text('Biz_idea_validator'), findsOneWidget);
    expect(find.text('Saved clients'), findsOneWidget);
    await tester.tap(find.text('Y'));
    await tester.pumpAndSettle();
    expect(find.textContaining('business name'), findsOneWidget);
  });

  testWidgets('answering the first question moves to the second',
      (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Y'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Test Pest Control');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.text('What kind of work do you do?'), findsOneWidget);
  });
}
