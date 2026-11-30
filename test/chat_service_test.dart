import 'package:flutter_test/flutter_test.dart';
import 'package:ahura/assessment_session_store.dart';
import 'package:ahura/chat/chat_service.dart';

class _MemoryStore implements SecureKeyValueStore {
  final values = <String, String>{};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;

  @override
  Future<void> delete(String key) async { values.remove(key); }

  @override
  Future<Map<String, String>> readAll() async => Map.of(values);
}

void main() {
  group('ChatMessage', () {
    test('serializes and restores a Persian message', () {
      final original = ChatMessage(
        id: 'message_1',
        role: ChatRole.user,
        text: 'این روزها مضطربم',
        createdAt: DateTime.utc(2026, 11, 30),
      );

      final restored = ChatMessage.fromJson(original.toJson());

      expect(restored.id, original.id);
      expect(restored.role, ChatRole.user);
      expect(restored.text, original.text);
      expect(restored.createdAt, original.createdAt);
    });

    test('rejects unsupported roles and oversized messages', () {
      expect(
        () => ChatMessage.fromJson({
          'id': 'm1',
          'role': 'system',
          'text': 'متن',
          'createdAt': DateTime.utc(2026).toIso8601String(),
        }),
        throwsFormatException,
      );
      expect(
        () => ChatMessage.fromJson({
          'id': 'm2',
          'role': 'user',
          'text': List.filled(6001, 'x').join(),
          'createdAt': DateTime.utc(2026).toIso8601String(),
        }),
        throwsFormatException,
      );
    });
  });

  group('ChatHistoryRepository', () {
    late _MemoryStore storage;
    late ChatHistoryRepository repository;

    setUp(() {
      storage = _MemoryStore();
      repository = ChatHistoryRepository(storage: storage);
    });

    test('saves, restores and clears conversation history', () async {
      final message = ChatMessage(
        id: 'm1',
        role: ChatRole.assistant,
        text: 'من اینجام تا بشنوم.',
        createdAt: DateTime.utc(2026, 11, 30),
      );

      await repository.save([message]);
      expect((await repository.load()).single.text, message.text);

      await repository.clear();
      expect(await repository.load(), isEmpty);
    });

    test('rejects histories above the message limit', () async {
      final messages = List.generate(
        101,
        (index) => ChatMessage(
          id: 'm$index',
          role: ChatRole.user,
          text: 'پیام',
          createdAt: DateTime.utc(2026, 11, 30),
        ),
      );

      expect(() => repository.save(messages), throwsArgumentError);
    });
  });
}
