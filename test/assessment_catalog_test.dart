import 'package:flutter_test/flutter_test.dart';
import 'package:ahura/assessment_catalog.dart';

void main() {
  group('Ahura comprehensive assessment catalog', () {
    test('contains twelve categories with exactly three complementary tracks', () {
      expect(completeAssessmentCatalog, hasLength(12));
      for (final category in completeAssessmentCatalog) {
        expect(category.assessments, hasLength(3));
        expect(category.assessments.map((item) => item.id).toSet(),
            hasLength(3));
      }
      final allIds = completeAssessmentCatalog
          .expand((category) => category.assessments)
          .map((item) => item.id)
          .toList();
      expect(allIds.toSet(), hasLength(36));
    });

    test('category report stays locked until all three tracks are completed', () {
      final category = _firstCategory();
      final progress = AssessmentCategoryProgress(
        category: category,
        statusByAssessmentId: {
          category.assessments[0].id: AssessmentStatus.completed,
          category.assessments[1].id: AssessmentStatus.inProgress,
        },
      );

      expect(progress.completedCount, 1);
      expect(progress.totalCount, 3);
      expect(progress.hasStarted, isTrue);
      expect(progress.canGenerateReport, isFalse);
    });

    test('category report unlocks only after the third completion', () {
      final category = _firstCategory();
      final progress = AssessmentCategoryProgress(
        category: category,
        statusByAssessmentId: {
          for (final assessment in category.assessments)
            assessment.id: AssessmentStatus.completed,
        },
      );

      expect(progress.completedCount, 3);
      expect(progress.canGenerateReport, isTrue);
    });

    test('missing progress defaults to not started', () {
      final category = _firstCategory();
      final progress = AssessmentCategoryProgress(
        category: category,
        statusByAssessmentId: const {},
      );

      expect(progress.statusOf(category.assessments.first.id),
          AssessmentStatus.notStarted);
      expect(progress.hasStarted, isFalse);
      expect(progress.canGenerateReport, isFalse);
    });
  });
}

AssessmentCategoryDefinition _firstCategory() => ahuraAssessmentCatalog.first;
