import 'package:flutter_test/flutter_test.dart';
import 'package:ahura/assessment_session_store.dart';
import 'package:ahura/chat_service.dart';

class _MemoryStore implements SecureKeyValueStore {
  final Map<String, String> values = {};
  @override
  Future<String?> read(String key) async => values[key];
  @override
  Future<void> write(String key, String value) async => values[key] = value;
  @override
  Future<void> delete(String key) async => values.remove(key);
  @override
  Future<Map<String, String>> readAll() async => Map.of(values);
}

void main() {
  group('Ahura chat', () {
    test('responds to anxiety with a reflective follow-up', () {
      const responder = AhuraChatResponder();
      final reply = responder.replyTo('این روزها اضطراب دارم');
      expect(reply, contains('این اضطراب بیشتر در چه موقعیت‌هایی'));
    });

    test('shows immediate safety guidance for self-harm language', () {
      const responder = AhuraChatResponder();
      final reply = responder.replyTo('گاهی به خودکشی فکر می‌کنم');
      expect(reply, contains('کمک فوری'));
      expect(reply, contains('در خطر فوری هستی'));
    });

    test('persists and restores the conversation securely through its store', () async {
      final storage = _MemoryStore();
      final repository = AhuraChatRepository(storage: storage);
      final message = AhuraChatMessage(
        id: 'm1',
        text: 'امروز حالم خوب نیست',
        isUser: true,
        createdAt: DateTime.utc(2026, 11, 29),
      );
      await repository.save([message]);
      final restored = await repository.load();
      expect(restored, hasLength(1));
      expect(restored.single.text, message.text);
      expect(restored.single.isUser, isTrue);
      await repository.clear();
      expect(await repository.load(), isEmpty);
    });

    test('rejects malformed or oversized history', () async {
      final storage = _MemoryStore();
      storage.values[AhuraChatRepository.storageKey] = '[{"id":"x","text":"","isUser":true,"createdAt":"2026-11-29T00:00:00Z"}]';
      final repository = AhuraChatRepository(storage: storage);
      expect(repository.load, throwsFormatException);
    });
  });
}
