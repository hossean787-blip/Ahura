import 'dart:convert';
import 'dart:io';

import '../assessment_session_store.dart';

enum ChatRole { user, assistant }

class ChatMessage {
  const ChatMessage({required this.id, required this.role, required this.text, required this.createdAt});
  final String id;
  final ChatRole role;
  final String text;
  final DateTime createdAt;

  Map<String, Object?> toJson() => {
    'id': id, 'role': role.name, 'text': text,
    'createdAt': createdAt.toUtc().toIso8601String(),
  };

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    final id = json['id'], role = json['role'], text = json['text'], createdAt = json['createdAt'];
    if (id is! String || !RegExp(r'^[a-zA-Z0-9_-]{1,80}$').hasMatch(id) ||
        role is! String || !['user', 'assistant'].contains(role) ||
        text is! String || text.isEmpty || text.length > 6000 || createdAt is! String) {
      throw const FormatException('Invalid chat message.');
    }
    return ChatMessage(id: id, role: ChatRole.values.byName(role), text: text, createdAt: DateTime.parse(createdAt));
  }
}

class ChatHistoryRepository {
  ChatHistoryRepository({required SecureKeyValueStore storage}) : _storage = storage;
  static const storageKey = 'ahura.chat.v1.history';
  final SecureKeyValueStore _storage;

  Future<List<ChatMessage>> load() async {
    final raw = await _storage.read(storageKey);
    if (raw == null) return const [];
    final decoded = jsonDecode(raw);
    if (decoded is! List || decoded.length > 100) throw const FormatException('Invalid chat history.');
    return decoded.map((item) {
      if (item is! Map<String, dynamic>) throw const FormatException('Invalid chat history item.');
      return ChatMessage.fromJson(item);
    }).toList(growable: false);
  }

  Future<void> save(List<ChatMessage> messages) async {
    if (messages.length > 100 || messages.any((message) => message.text.length > 6000)) {
      throw ArgumentError('Chat history limit exceeded.');
    }
    await _storage.write(storageKey, jsonEncode(messages.map((message) => message.toJson()).toList()));
  }

  Future<void> clear() => _storage.delete(storageKey);
}

abstract interface class ChatAssistantClient {
  Future<String> reply({required List<ChatMessage> history, required String userMessage});
}

class ChatServiceNotConfigured implements Exception {
  const ChatServiceNotConfigured();
  @override
  String toString() => 'سرویس هوشمند اهورا هنوز پیکربندی نشده است.';
}

/// Connects only to Ahura's HTTPS API. Model-provider credentials stay server-side.
class AhuraApiChatClient implements ChatAssistantClient {
  AhuraApiChatClient({required this.baseUrl, HttpClient? httpClient})
      : _httpClient = httpClient ?? HttpClient();

  final String baseUrl;
  final HttpClient _httpClient;

  @override
  Future<String> reply({required List<ChatMessage> history, required String userMessage}) async {
    final uri = Uri.tryParse(baseUrl);
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      throw const ChatServiceNotConfigured();
    }
    if (userMessage.trim().isEmpty || userMessage.length > 6000) {
      throw ArgumentError('پیام خالی یا بیش از اندازه طولانی است.');
    }

    final request = await _httpClient.postUrl(uri.resolve('/v1/chat')).timeout(const Duration(seconds: 10));
    request.headers.contentType = ContentType.json;
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    request.write(jsonEncode({
      'message': userMessage.trim(),
      'history': history.map((item) => {'role': item.role.name, 'content': item.text}).toList(),
      'locale': 'fa-IR',
      'app': 'ahura-android',
    }));

    final response = await request.close().timeout(const Duration(seconds: 35));
    final body = await response.transform(utf8.decoder).join();
    if (body.length > 50000) throw const FormatException('پاسخ سرویس بیش از اندازه بزرگ است.');
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException('سرویس گفت‌وگو پاسخ ناموفق داد (' + response.statusCode.toString() + ').');
    }
    final decoded = jsonDecode(body);
    if (decoded is! Map<String, dynamic> || decoded['reply'] is! String ||
        (decoded['reply'] as String).trim().isEmpty || (decoded['reply'] as String).length > 12000) {
      throw const FormatException('ساختار پاسخ سرویس معتبر نیست.');
    }
    return (decoded['reply'] as String).trim();
  }

  void close() => _httpClient.close(force: true);
}
