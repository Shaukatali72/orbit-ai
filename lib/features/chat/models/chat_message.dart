class ChatReply {
  const ChatReply({required this.text, required this.mode});

  factory ChatReply.fromJson(Map<String, Object?> json) {
    final text = json['reply'];
    final mode = json['mode'];
    if (text is! String ||
        text.trim().isEmpty ||
        (mode != 'demo' && mode != 'live')) {
      throw const FormatException('Invalid chat response');
    }
    return ChatReply(text: text, mode: mode! as String);
  }

  final String text;
  final String mode;
}

class ChatMessage {
  const ChatMessage({required this.text, required this.isUser, this.mode});

  final String text;
  final bool isUser;
  final String? mode;
}

class ChatState {
  const ChatState({
    this.messages = const [],
    this.isSending = false,
    this.failedMessage,
  });

  final List<ChatMessage> messages;
  final bool isSending;
  final String? failedMessage;
}
