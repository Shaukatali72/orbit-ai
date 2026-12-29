import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_ai/features/chat/models/chat_message.dart';
import 'package:orbit_ai/features/chat/repository/chat_repository.dart';
import 'package:orbit_ai/main.dart';

class TestChatRepository implements ChatRepository {
  TestChatRepository({this.fail = false});
  final bool fail;
  final List<String> messages = [];

  @override
  Future<ChatReply> send(String message) async {
    messages.add(message);
    if (fail) throw const FormatException('offline');
    return const ChatReply(text: 'Your response', mode: 'demo');
  }
}

void main() {
  Future<void> openChat(
    WidgetTester tester,
    TestChatRepository repository,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [chatRepositoryProvider.overrideWithValue(repository)],
        child: const OrbitApp(),
      ),
    );
    await tester.tap(find.text('AI Chat').first);
    await tester.pumpAndSettle();
  }

  testWidgets('home opens chat and sends message', (tester) async {
    final repository = TestChatRepository();
    await openChat(tester, repository);
    await tester.enterText(find.byType(TextField), 'Plan my day');
    await tester.tap(find.byTooltip('Send message'));
    await tester.pumpAndSettle();
    expect(repository.messages, ['Plan my day']);
    expect(find.text('Your response'), findsOneWidget);
    expect(find.text('DEMO RESPONSE'), findsOneWidget);
  });

  testWidgets('blank message cannot send', (tester) async {
    final repository = TestChatRepository();
    await openChat(tester, repository);
    await tester.enterText(find.byType(TextField), '  ');
    await tester.tap(find.byTooltip('Send message'));
    await tester.pumpAndSettle();
    expect(repository.messages, isEmpty);
  });

  testWidgets('network error offers retry', (tester) async {
    final repository = TestChatRepository(fail: true);
    await openChat(tester, repository);
    await tester.enterText(find.byType(TextField), 'Hello');
    await tester.tap(find.byTooltip('Send message'));
    await tester.pumpAndSettle();
    expect(find.text('Could not connect. Try again.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });
}
