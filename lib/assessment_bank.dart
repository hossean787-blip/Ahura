import 'assessment_catalog.dart';
import 'assessment_exploratory_bank.dart';
import 'assessment_additional_bank_part1.dart';
import 'assessment_additional_bank_part2.dart';
import 'assessment_item_expansion_base.dart';
import 'assessment_item_expansion_part1.dart';
import 'assessment_item_expansion_part2.dart';

const _itemExpansions = <String, List<String>>{
  ...ahuraExpansionBase,
  ...ahuraExpansionPart1,
  ...ahuraExpansionPart2,
};

ExploratoryAssessment _mapActiveCategory(ExploratoryAssessment source) {
  final categoryId = source.id == 'mental_health_support' ||
          source.id == 'mental_health_resilience'
      ? 'resilience'
      : source.categoryId;
  if (categoryId == source.categoryId) return source;
  return ExploratoryAssessment(
    id: source.id,
    title: source.title,
    categoryId: categoryId,
    intro: source.intro,
    contextGate: source.contextGate,
    items: source.items,
    reverseScoredItemIndexes: source.reverseScoredItemIndexes,
  );
}

ExploratoryAssessment _expandAssessment(ExploratoryAssessment source) {
  final additional = _itemExpansions[source.id];
  if (additional == null || additional.length != 15) {
    throw StateError('Assessment expansion missing or invalid for ${source.id}');
  }
  return ExploratoryAssessment(
    id: source.id,
    title: source.title,
    categoryId: source.categoryId,
    intro: source.intro,
    contextGate: source.contextGate,
    items: List<String>.unmodifiable([...source.items, ...additional]),
    reverseScoredItemIndexes: source.reverseScoredItemIndexes,
  );
}

/// Active question bank: 36 exploratory tracks, 33 items per track.
/// Each main category therefore has 99 core items across its three tracks.
final allAhuraExploratoryAssessments = List<ExploratoryAssessment>.unmodifiable([
  ...ahuraExploratoryAssessments
      .where((item) => item.id != 'mental_health_function')
      .map(_mapActiveCategory)
      .map(_expandAssessment),
  ...ahuraAdditionalAssessmentsPart1.map(_expandAssessment),
  ...ahuraAdditionalAssessmentsPart2.map(_expandAssessment),
]);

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
    if (items.length != 3 || items.any((item) => item.items.length != 33)) {
      return false;
    }
  }
  return allAhuraExploratoryAssessments.every((item) =>
      item.items.every((question) => question.trim().isNotEmpty) &&
      item.reverseScoredItemIndexes.every(
          (index) => index >= 0 && index < item.items.length));
}
