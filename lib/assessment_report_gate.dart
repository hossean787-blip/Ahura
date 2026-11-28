import 'assessment_catalog.dart';
import 'assessment_session_store.dart';

/// Completion-only report metadata. It deliberately contains no diagnosis,
/// severity label, or inferred clinical score.
class AssessmentCategoryReport {
  AssessmentCategoryReport._({
    required this.categoryId,
    required this.completedAssessmentIds,
    required this.generatedAt,
  });

  final String categoryId;
  final List<String> completedAssessmentIds;
  final DateTime generatedAt;

  static AssessmentCategoryReport? tryBuild({
    required AssessmentCategoryDefinition category,
    required List<AssessmentSession> sessions,
    DateTime? now,
  }) {
    final byId = <String, AssessmentSession>{};
    for (final session in sessions) {
      if (session.isCompleted) {
        byId[session.assessmentId] = session;
      }
    }

    final requiredIds = category.assessments.map((item) => item.id).toList();
    if (requiredIds.length != 3 ||
        requiredIds.any((id) => !byId.containsKey(id))) {
      return null;
    }

    return AssessmentCategoryReport._(
      categoryId: category.id,
      completedAssessmentIds: List.unmodifiable(requiredIds),
      generatedAt: (now ?? DateTime.now()).toUtc(),
    );
  }
}
