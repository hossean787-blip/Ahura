import 'assessment_catalog.dart';
import 'assessment_exploratory_bank.dart';
import 'assessment_additional_bank_part1.dart';
import 'assessment_additional_bank_part2.dart';

/// Complete active catalog. The retired general-functioning exploratory item
/// set is excluded because the current twelve-domain plan assigns those slots
/// to the distinct resilience pathway.
final allAhuraExploratoryAssessments = <ExploratoryAssessment>[
  ...ahuraExploratoryAssessments.where((item) => item.id != 'mental_health_function'),
  ...ahuraAdditionalAssessmentsPart1,
  ...ahuraAdditionalAssessmentsPart2,
];

bool isAhuraExpandedAssessmentCatalogValid() {
  final categories = completeAssessmentCatalog;
  if (categories.length != 12 || allAhuraExploratoryAssessments.length != 36) {
    return false;
  }
  final ids = allAhuraExploratoryAssessments.map((item) => item.id).toSet();
  if (ids.length != 36) return false;
  for (final category in categories) {
    if (category.assessments.length != 3) return false;
    final items = allAhuraExploratoryAssessments
        .where((item) => item.categoryId == category.id)
        .toList(growable: false);
    if (items.length != 3 || items.any((item) => item.items.length != 18)) {
      return false;
    }
  }
  return allAhuraExploratoryAssessments.every((item) =>
      item.items.every((question) => question.trim().isNotEmpty) &&
      item.reverseScoredItemIndexes.every(
          (index) => index >= 0 && index < item.items.length));
}
