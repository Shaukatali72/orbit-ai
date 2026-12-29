import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:orbit_ai/features/chat/models/chat_message.dart';

// Repository boundary keeps the controller independent of the transport.
// ignore: one_member_abstracts
abstract interface class ChatRepository {
  Future<ChatReply> send(String message);
}

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  const configured = String.fromEnvironment('ORBIT_API_URL');
  final baseUrl = configured.isNotEmpty
      ? configured
      : Platform.isAndroid
      ? 'http://10.0.2.2:8000'
      : 'http://127.0.0.1:8000';
  return HttpChatRepository(Uri.parse(baseUrl));
});

class HttpChatRepository implements ChatRepository {
  const HttpChatRepository(this.baseUri);

  final Uri baseUri;

  @override
  Future<ChatReply> send(String message) async {
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 10);
    try {
      final request = await client.postUrl(baseUri.resolve('/v1/chat'));
      request.headers.contentType = ContentType.json;
      const token = String.fromEnvironment('PORTFOLIO_ACCESS_TOKEN');
      if (token.isNotEmpty && baseUri.scheme == 'https') {
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
      }
      request.write(jsonEncode({'message': message}));
      final response = await request.close().timeout(
        const Duration(seconds: 40),
      );
      if (response.statusCode != HttpStatus.ok) {
        throw const HttpException('Chat service unavailable');
      }
      final body = await response
          .transform(utf8.decoder)
          .join()
          .timeout(
            const Duration(seconds: 15),
          );
      final json = jsonDecode(body);
      if (json is! Map<String, Object?>) {
        throw const FormatException('Invalid response');
      }
      return ChatReply.fromJson(json);
    } finally {
      client.close(force: true);
    }
  }
}
