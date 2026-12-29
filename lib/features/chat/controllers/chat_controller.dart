import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:orbit_ai/features/chat/models/chat_message.dart';
import 'package:orbit_ai/features/chat/repository/chat_repository.dart';

final chatControllerProvider = NotifierProvider<ChatController, ChatState>(
  ChatController.new,
);

class ChatController extends Notifier<ChatState> {
  @override
  ChatState build() => const ChatState();

  Future<void> send(String input) async {
    final message = input.trim();
    if (message.isEmpty || message.length > 4000 || state.isSending) return;
    final messages = [
      ...state.messages,
      ChatMessage(text: message, isUser: true),
    ];
    await _request(message, messages);
  }

  Future<void> retry() async {
    final failed = state.failedMessage;
    if (failed == null || state.isSending) return;
    await _request(failed, state.messages);
  }

  Future<void> _request(String message, List<ChatMessage> messages) async {
    final repository = ref.read(chatRepositoryProvider);
    state = ChatState(messages: List.unmodifiable(messages), isSending: true);
    try {
      final reply = await repository.send(message);
      if (!ref.mounted) return;
      state = ChatState(
        messages: List.unmodifiable([
          ...messages,
          ChatMessage(text: reply.text, isUser: false, mode: reply.mode),
        ]),
      );
    } on Exception {
      if (!ref.mounted) return;
      state = ChatState(
        messages: List.unmodifiable(messages),
        failedMessage: message,
      );
    }
  }
}
