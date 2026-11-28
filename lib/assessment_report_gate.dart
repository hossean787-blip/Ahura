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
    final requiredIds = category.assessments.map((item) => item.id).toList();
    if (requiredIds.length != 3 || requiredIds.toSet().length != 3) {
      return null;
    }

    // Only the latest attempt for each assessment determines its current state.
    // A restarted/in-progress attempt must invalidate an older completion.
    final latestById = <String, AssessmentSession>{};
    for (final session in sessions) {
      if (!requiredIds.contains(session.assessmentId)) continue;
      final previous = latestById[session.assessmentId];
      if (previous == null || session.updatedAt.isAfter(previous.updatedAt)) {
        latestById[session.assessmentId] = session;
      }
    }

    if (requiredIds.any((id) {
      final session = latestById[id];
      if (session?.isCompleted != true) return true;
      final total = session!.answers.length;
      final answered = session.answers.whereType<int>().length;
      return total == 0 || answered < (total * 0.8).ceil();
    })) {
      return null;
    }

    return AssessmentCategoryReport._(
      categoryId: category.id,
      completedAssessmentIds: List.unmodifiable(requiredIds),
      generatedAt: (now ?? DateTime.now()).toUtc(),
    );
  }
}
