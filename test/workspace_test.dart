import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_ai/main.dart';

void main() {
  testWidgets('create and complete task', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: OrbitApp()));
    await tester.scrollUntilVisible(find.text('AI Tasks'), 150);
    await tester.tap(find.text('AI Tasks'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('task-input')),
      'Review sprint',
    );
    await tester.tap(find.byTooltip('Add task'));
    await tester.pumpAndSettle();
    expect(find.text('Review sprint'), findsOneWidget);
    await tester.tap(find.text('Review sprint'));
    await tester.pumpAndSettle();
    expect(find.text('1 of 1 completed'), findsOneWidget);
  });

  testWidgets('paste and reopen a document', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: OrbitApp()));
    await tester.tap(find.text('Documents'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add text document'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('document-title')),
      'Sprint notes',
    );
    await tester.enterText(
      find.byKey(const Key('document-body')),
      'Ship tested features.',
    );
    await tester.tap(find.text('Save document'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sprint notes'));
    await tester.pumpAndSettle();
    expect(find.text('Ship tested features.'), findsOneWidget);
  });
}
