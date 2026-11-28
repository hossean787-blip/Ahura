import 'package:flutter_test/flutter_test.dart';
import 'package:ahura/assessment_catalog.dart';
import 'package:ahura/assessment_progress_service.dart';
import 'package:ahura/assessment_session_store.dart';

class _MemoryStore implements SecureKeyValueStore {
  final values = <String, String>{};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async { values[key] = value; }

  @override
  Future<void> delete(String key) async { values.remove(key); }

  @override
  Future<Map<String, String>> readAll() async => Map.of(values);
}

AssessmentSession _session(String id, {bool complete = false, int minute = 0}) {
  final start = DateTime.utc(2026, 11, 28, 10);
  final answers = List<int?>.filled(33, complete ? 0 : null);
  if (!complete) {
    answers[0] = 0;
    answers[2] = 1;
  }
  return AssessmentSession(
    assessmentId: id,
    startedAt: start,
    updatedAt: start.add(Duration(minutes: minute)),
    completedAt: complete ? start.add(Duration(minutes: minute)) : null,
    answers: answers,
  );
}

void main() {
  group('AssessmentProgressService', () {
    late _MemoryStore storage;
    late AssessmentSessionStore sessions;
    late AssessmentProgressService service;

    setUp(() {
      storage = _MemoryStore();
      sessions = AssessmentSessionStore(storage: storage);
      service = AssessmentProgressService(store: sessions);
    });

    test('joins stored sessions to twelve categories and thirty-six tracks', () async {
      final first = completeAssessmentCatalog.first;
      await sessions.save(_session(first.assessments[0].id, complete: true));
      await sessions.save(_session(first.assessments[1].id));

      final result = await service.load();

      expect(result, hasLength(12));
      expect(result.first.progress.totalCount, 3);
      expect(result.first.progress.completedCount, 1);
      expect(result.first.progress.statusOf(first.assessments[1].id),
          AssessmentStatus.inProgress);
      expect(result.first.reportAvailable, isFalse);
      expect(result.skip(1).every((item) => !item.progress.hasStarted), isTrue);
    });

    test('only three completed distinct sessions unlock a category report', () async {
      final category = ahuraAssessmentCatalog.first;
      for (final assessment in category.assessments) {
        await sessions.save(_session(assessment.id, complete: true));
      }

      final result = await service.load();

      expect(result.first.progress.completedCount, 3);
      expect(result.first.reportAvailable, isTrue);
      expect(result.first.report!.completedAssessmentIds.toSet(),
          category.assessments.map((item) => item.id).toSet());
    });

    test('does not count completed sessions from the superseded six-item version', () async {
      final id = ahuraAssessmentCatalog.first.assessments.first.id;
      final start = DateTime.utc(2026, 11, 28, 10);
      await sessions.save(AssessmentSession(
        assessmentId: id,
        startedAt: start,
        updatedAt: start,
        completedAt: start,
        answers: List<int?>.filled(6, 0),
      ));

      final result = await service.load();

      expect(result.first.progress.completedCount, 0);
      expect(result.first.progress.statusOf(id), AssessmentStatus.notStarted);
      expect(result.first.reportAvailable, isFalse);
    });

    test('deletes one session and securely purges only assessment-prefixed keys', () async {
      await sessions.save(_session('anxiety_worry'));
      await storage.write('unrelated.preference', 'keep');

      await service.deleteSession('anxiety_worry');
      await sessions.save(_session('anxiety_social'));
      await service.deleteAllSessions();

      expect(await sessions.loadAll(), isEmpty);
      expect(storage.values, {'unrelated.preference': 'keep'});
    });

    test('rejects a response outside the five-point scale', () {
      expect(
        () => AssessmentSession(
          assessmentId: 'invalid',
          startedAt: DateTime.utc(2026),
          updatedAt: DateTime.utc(2026),
          answers: const [5],
        ),
        throwsArgumentError,
      );
    });

    test('a restarted in-progress attempt removes completed status from progress', () async {
      final category = ahuraAssessmentCatalog.first;
      for (final assessment in category.assessments) {
        await sessions.save(_session(assessment.id, complete: true, minute: 1));
      }
      final first = category.assessments.first;
      await sessions.save(_session(first.id, minute: 5));

      final result = await service.load();

      expect(result.first.progress.completedCount, 2);
      expect(result.first.progress.statusOf(first.id), AssessmentStatus.inProgress);
      expect(result.first.reportAvailable, isFalse);
    });

  });
}
