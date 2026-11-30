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
    reverseScoredItemIndexes: <int>{
      ...source.reverseScoredItemIndexes,
      ...(_additionalReverseIndexes[source.id] ?? const <int>{})
          .map((index) => source.items.length + index),
    },
  );
}

const _additionalReverseIndexes = <String, Set<int>>{
  'depression_symptoms': {3, 13},
  'depression_rumination': {2, 7, 13},
  'depression_function': {2, 7, 11, 14},
  'stress_perceived': {2, 6, 11, 14},
  'stress_burnout': {2, 6, 11, 14},
  'stress_coping': {0, 1, 3, 5, 7, 9, 10, 11, 13},
  'mental_health_support': {0, 2, 4, 6, 8, 9, 11, 13, 14},
  'mental_health_resilience': {0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14},
  'relationships_attachment': {5, 8, 11, 13},
  'relationships_communication': {1, 3, 6, 8, 10, 12, 14},
  'relationships_conflict': {2, 5, 7, 9, 11, 13},
  'self_esteem_worth': {3, 6, 9, 11, 13},
  'self_esteem_concept': {1, 3, 5, 7, 10, 12, 14},
  'self_esteem_identity': {1, 4, 7, 9, 11, 13, 14},
  'emotion_awareness': {1, 4, 7, 9, 11, 13},
  'emotion_regulation': {0, 2, 4, 6, 8, 9, 10, 12, 14},
  'emotion_impulse': {2, 5, 8, 11, 13, 14},
  'sleep_quality': {3, 6, 9, 14},
  'sleep_routine': {1, 4, 6, 9, 11, 13},
  'sleep_energy': {1, 4, 7, 9, 11, 13, 14},
  'cognition_attention': {2, 5, 9, 12, 14},
  'cognition_memory': {1, 4, 5, 7, 9, 11, 14},
  'cognition_planning': {1, 5, 7, 9, 11, 13},
  'trauma_reactions': {2, 5, 6, 8, 11, 14},
  'trauma_safety': {2, 5, 7, 9, 11, 13, 14},
  'trauma_adaptation': {2, 4, 6, 7, 9, 11, 13, 14},
  'grief_loss': {2, 6, 9, 11, 13},
  'grief_adjustment': {2, 5, 7, 9, 11, 13, 14},
  'grief_meaning': {2, 4, 6, 8, 10, 12, 13, 14},
  'body_image_satisfaction': {2, 6, 9, 11, 13},
  'body_image_food': {2, 6, 9, 12, 14},
  'body_image_patterns': {1, 4, 7, 9, 11, 13, 14},
  'resilience_meaning': {1, 3, 5, 7, 9, 10, 12, 13, 14},
};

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
    reverseScoredItemIndexes: <int>{
      ...source.reverseScoredItemIndexes,
      ...(_additionalReverseIndexes[source.id] ?? const <int>{})
          .map((index) => source.items.length + index),
    },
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
