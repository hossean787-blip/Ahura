import 'package:flutter_test/flutter_test.dart';
import 'package:ahura/assessment_session_store.dart';

class _MemorySecureStore implements SecureKeyValueStore {
  final Map<String, String> values = {};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async {
    values[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    values.remove(key);
  }

  @override
  Future<Map<String, String>> readAll() async => Map.of(values);
}

void main() {
  group('AssessmentSessionStore', () {
    late _MemorySecureStore secureStore;
    late AssessmentSessionStore store;

    setUp(() {
      secureStore = _MemorySecureStore();
      store = AssessmentSessionStore(storage: secureStore);
    });

    test('saves and restores an in-progress session without losing answers',
        () async {
      final session = AssessmentSession(
        assessmentId: 'anxiety_worry',
        startedAt: DateTime.utc(2026, 11, 28, 10),
        updatedAt: DateTime.utc(2026, 11, 28, 10, 5),
        answers: [0, 2, null, 1],
      );

      await store.save(session);
      final restored = await store.load('anxiety_worry');

      expect(restored, isNotNull);
      expect(restored!.answers, [0, 2, null, 1]);
      expect(restored.isCompleted, isFalse);
    });

    test('persists five-point exploratory responses', () async {
      final session = AssessmentSession(
        assessmentId: 'stress_coping',
        startedAt: DateTime.utc(2026, 11, 28, 10),
        updatedAt: DateTime.utc(2026, 11, 28, 10, 5),
        answers: [0, 1, 2, 3, 4, null],
      );
      await store.save(session);
      final restored = await store.load('stress_coping');
      expect(restored!.answers, [0, 1, 2, 3, 4, null]);
    });

    test('rejects out-of-range answers and unsafe identifiers', () async {
      expect(
        () => AssessmentSession(
          assessmentId: 'valid_id',
          startedAt: DateTime.utc(2026),
          updatedAt: DateTime.utc(2026),
          answers: [5],
        ),
        throwsArgumentError,
      );
      await expectLater(store.load('../private'), throwsArgumentError);
    });

    test('deletes a session and lists remaining sessions by latest update',
        () async {
      final older = AssessmentSession(
        assessmentId: 'first',
        startedAt: DateTime.utc(2026, 11, 27),
        updatedAt: DateTime.utc(2026, 11, 27),
        answers: [1],
      );
      final newer = AssessmentSession(
        assessmentId: 'second',
        startedAt: DateTime.utc(2026, 11, 28),
        updatedAt: DateTime.utc(2026, 11, 28),
        answers: [0, 1],
      );

      await store.save(older);
      await store.save(newer);
      final all = await store.loadAll();

      expect(all.map((item) => item.assessmentId), ['second', 'first']);
      await store.delete('first');
      expect(await store.load('first'), isNull);
      expect(await store.loadAll(), hasLength(1));
    });

    test('preserves skipped items in a completed exploratory session', () async {
      final session = AssessmentSession(
        assessmentId: 'worry',
        startedAt: DateTime.utc(2026, 11, 28, 10),
        updatedAt: DateTime.utc(2026, 11, 28, 10, 5),
        completedAt: DateTime.utc(2026, 11, 28, 10, 5),
        answers: [0, null, 2],
      );
      await store.save(session);
      final restored = await store.load('worry');
      expect(restored, isNotNull);
      expect(restored!.isCompleted, isTrue);
      expect(restored.answers, [0, null, 2]);
    });

    test('rejects inconsistent session timestamps', () {
      expect(
        () => AssessmentSession(
          assessmentId: 'time_order',
          startedAt: DateTime.utc(2026, 11, 28, 12),
          updatedAt: DateTime.utc(2026, 11, 28, 11),
          answers: const [0],
        ),
        throwsArgumentError,
      );
      expect(
        () => AssessmentSession(
          assessmentId: 'time_order',
          startedAt: DateTime.utc(2026, 11, 28, 10),
          updatedAt: DateTime.utc(2026, 11, 28, 12),
          completedAt: DateTime.utc(2026, 11, 28, 11),
          answers: const [0],
        ),
        throwsArgumentError,
      );
    });

    test('rejects empty assessment sessions', () {
      expect(
        () => AssessmentSession(
          assessmentId: 'empty',
          startedAt: DateTime.utc(2026),
          updatedAt: DateTime.utc(2026),
          completedAt: DateTime.utc(2026),
          answers: const [],
        ),
        throwsArgumentError,
      );
    });

  });
}
