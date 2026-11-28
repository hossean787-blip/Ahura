import 'assessment_catalog.dart';
import 'assessment_bank.dart';
import 'assessment_report_gate.dart';
import 'assessment_session_store.dart';

/// Read model joining persisted sessions to the immutable 12x3 catalog.
class AssessmentProgressSnapshot {
  const AssessmentProgressSnapshot({
    required this.category,
    required this.progress,
    required this.report,
  });

  final AssessmentCategoryDefinition category;
  final AssessmentCategoryProgress progress;
  final AssessmentCategoryReport? report;

  bool get reportAvailable => report != null;
}

class AssessmentProgressService {
  AssessmentProgressService({required AssessmentSessionStore store})
      : _store = store;

  final AssessmentSessionStore _store;

  Future<List<AssessmentProgressSnapshot>> load() async {
    final sessions = await _store.loadAll();
    final validSessions = sessions.where((session) {
      for (final definition in completeAssessmentCatalog.expand((item) => item.assessments)) {
        if (definition.id == session.assessmentId) {
          final matches = allAhuraExploratoryAssessments.where((item) => item.id == definition.id);
          if (matches.isEmpty) return false;
          final bank = matches.first;
          if (session.answers.length != bank.items.length) return false;
          if (session.isCompleted &&
              session.answers.whereType<int>().length < (bank.items.length * 0.8).ceil()) {
            return false;
          }
          return true;
        }
      }
      return true;
    }).toList(growable: false);
    final byId = <String, AssessmentSession>{};
    for (final session in validSessions) {
      final existing = byId[session.assessmentId];
      if (existing == null || session.updatedAt.isAfter(existing.updatedAt)) {
        byId[session.assessmentId] = session;
      }
    }

    return completeAssessmentCatalog.map((category) {
      final statuses = <String, AssessmentStatus>{};
      for (final assessment in category.assessments) {
        final session = byId[assessment.id];
        statuses[assessment.id] = session == null
            ? AssessmentStatus.notStarted
            : session.isCompleted
                ? AssessmentStatus.completed
                : AssessmentStatus.inProgress;
      }
      final progress = AssessmentCategoryProgress(
        category: category,
        statusByAssessmentId: statuses,
      );
      return AssessmentProgressSnapshot(
        category: category,
        progress: progress,
        report: AssessmentCategoryReport.tryBuild(
          category: category,
          sessions: validSessions,
        ),
      );
    }).toList(growable: false);
  }

  Future<void> deleteSession(String assessmentId) =>
      _store.delete(assessmentId);

  /// Deletes all assessment sessions without touching unrelated secure data.
  Future<void> deleteAllSessions() => _store.deleteAll();
}
