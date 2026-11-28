import 'package:flutter_test/flutter_test.dart';
import 'package:ahura/assessment_catalog.dart';
import 'package:ahura/assessment_report_gate.dart';
import 'package:ahura/assessment_session_store.dart';

AssessmentSession _completed(String id) {
  final time = DateTime.utc(2026, 11, 28);
  return AssessmentSession(
    assessmentId: id,
    startedAt: time,
    updatedAt: time,
    completedAt: time,
    answers: List<int?>.filled(10, 0),
  );
}

void main() {
  test('category report cannot be built until all three distinct tracks finish',
      () {
    final category = ahuraAssessmentCatalog.first;
    final sessions = [
      _completed(category.assessments[0].id),
      _completed(category.assessments[1].id),
    ];

    expect(
      AssessmentCategoryReport.tryBuild(category: category, sessions: sessions),
      isNull,
    );
  });

  test('category report metadata is built only from three completed sessions',
      () {
    final category = ahuraAssessmentCatalog.first;
    final sessions = category.assessments
        .map((item) => _completed(item.id))
        .toList();

    final report = AssessmentCategoryReport.tryBuild(
      category: category,
      sessions: sessions,
      now: DateTime.utc(2026, 11, 28, 12),
    );

    expect(report, isNotNull);
    expect(report!.categoryId, category.id);
    expect(report.completedAssessmentIds, hasLength(3));
    expect(report.generatedAt, DateTime.utc(2026, 11, 28, 12));
  });

  test('incomplete sessions do not unlock a category report', () {
    final category = ahuraAssessmentCatalog.first;
    final time = DateTime.utc(2026, 11, 28);
    final sessions = [
      _completed(category.assessments[0].id),
      AssessmentSession(
        assessmentId: category.assessments[1].id,
        startedAt: time,
        updatedAt: time,
        answers: const [0, null, 1],
      ),
      _completed(category.assessments[2].id),
    ];

    expect(
      AssessmentCategoryReport.tryBuild(category: category, sessions: sessions),
      isNull,
    );
  });

  test('a completed session with too many skipped items does not unlock a report', () {
    final category = ahuraAssessmentCatalog.first;
    final sessions = [
      _completed(category.assessments[0].id),
      _completed(category.assessments[1].id),
      AssessmentSession(
        assessmentId: category.assessments[2].id,
        startedAt: DateTime.utc(2026, 11, 28),
        updatedAt: DateTime.utc(2026, 11, 28),
        completedAt: DateTime.utc(2026, 11, 28),
        answers: const [0, 1, null, null, null, null, null, null, null, null],
      ),
    ];
    expect(AssessmentCategoryReport.tryBuild(category: category, sessions: sessions), isNull);
  });

  test('a newer in-progress retry invalidates an older completed attempt', () {
    final category = ahuraAssessmentCatalog.first;
    final oldTime = DateTime.utc(2026, 11, 28, 10);
    final newTime = DateTime.utc(2026, 11, 28, 11);
    final sessions = [
      for (final item in category.assessments) _completed(item.id),
      AssessmentSession(
        assessmentId: category.assessments.first.id,
        startedAt: oldTime,
        updatedAt: newTime,
        answers: const [0, null, 1],
      ),
    ];

    expect(
      AssessmentCategoryReport.tryBuild(category: category, sessions: sessions),
      isNull,
    );
  });

}
