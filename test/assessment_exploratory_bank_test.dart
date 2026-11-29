import 'package:flutter_test/flutter_test.dart';
import 'package:ahura/assessment_exploratory_bank.dart';
import 'package:ahura/assessment_bank.dart';
import 'package:ahura/assessment_catalog.dart';

void main() {
  test('the exploratory bank contains 12 unique assessments across four groups', () {
    expect(ahuraExploratoryAssessments, hasLength(12));
    expect(isExploratoryAssessmentCatalogValid(), isTrue);
    expect(
      ahuraExploratoryAssessments.map((item) => item.id).toSet(),
      hasLength(12),
    );
  });

  test('the active bank covers all twelve categories and thirty-six tracks', () {
    expect(isAhuraExpandedAssessmentCatalogValid(), isTrue);
    expect(allAhuraExploratoryAssessments, hasLength(36));
    for (final category in completeAssessmentCatalog) {
      final scales = allAhuraExploratoryAssessments
          .where((item) => item.categoryId == category.id);
      expect(scales, hasLength(3), reason: category.id);
      expect(scales.fold<int>(0, (sum, scale) => sum + scale.items.length),
          99, reason: category.id);
      for (final scale in scales) {
        expect(scale.items, hasLength(33), reason: scale.id);
        expect(scale.items.toSet(), hasLength(33), reason: scale.id);
        expect(scale.maximumScore, 132, reason: scale.id);
      }
    }
  });

  test('all 36 expanded tracks apply reverse keys to appended items', () {
    for (final assessment in allAhuraExploratoryAssessments) {
      if (assessment.categoryId != 'anxiety') {
        expect(
          assessment.reverseScoredItemIndexes.any((index) => index >= 18),
          isTrue,
          reason: assessment.id,
        );
      }
      expect(
        assessment.scoreForResponses(List<int>.filled(33, 0)),
        assessment.reverseScoredItemIndexes.length * 4,
        reason: assessment.id,
      );
      expect(
        assessment.scoreForResponses(List<int>.filled(33, 4)),
        (33 - assessment.reverseScoredItemIndexes.length) * 4,
        reason: assessment.id,
      );
    }
  });

  test('every catalog track resolves to exactly one playable bank', () {
    for (final category in completeAssessmentCatalog) {
      for (final definition in category.assessments) {
        final matches = allAhuraExploratoryAssessments
            .where((assessment) => assessment.id == definition.id)
            .toList(growable: false);
        expect(matches, hasLength(1), reason: definition.id);
        expect(matches.single.categoryId, category.id, reason: definition.id);
        expect(matches.single.items, hasLength(33), reason: definition.id);
      }
    }
  });

  test('each assessment has eighteen non-empty original prompts', () {
    for (final assessment in ahuraExploratoryAssessments) {
      expect(assessment.items, hasLength(18), reason: assessment.id);
      expect(
        assessment.items.every((item) => item.trim().isNotEmpty),
        isTrue,
        reason: assessment.id,
      );
      expect(assessment.maximumScore, 72);
    }
  });

  test('reverse-keyed positive constructs produce consistent descriptive scores', () {
    final coping = ahuraExploratoryAssessments
        .singleWhere((item) => item.id == 'stress_coping');
    expect(coping.scoreForResponses(List<int>.filled(18, 4)), 0);
    expect(coping.scoreForResponses(List<int>.filled(18, 0)), 72);

    final worry = ahuraExploratoryAssessments
        .singleWhere((item) => item.id == 'anxiety_worry');
    expect(worry.scoreForResponses(List<int>.filled(18, 4)), 72);
    final functioning = ahuraExploratoryAssessments
        .singleWhere((item) => item.id == 'mental_health_function');
    expect(functioning.scoreForResponses(List<int>.filled(18, 4)), 4);

    final support = ahuraExploratoryAssessments
        .singleWhere((item) => item.id == 'mental_health_support');
    expect(support.scoreForResponses(List<int>.filled(18, 4)), 4);

    final resilience = ahuraExploratoryAssessments
        .singleWhere((item) => item.id == 'mental_health_resilience');
    expect(resilience.scoreForResponses(List<int>.filled(18, 4)), 0);
  });

  test('invalid response values and lengths are rejected', () {
    final item = ahuraExploratoryAssessments.first;
    expect(() => item.scoreForResponses([0, 1]), throwsArgumentError);
    expect(() => item.scoreForResponses(List<int>.filled(18, 5)), throwsArgumentError);
  });

  test('burnout pathway clearly declares its context limitation', () {
    final burnout = ahuraExploratoryAssessments
        .singleWhere((item) => item.id == 'stress_burnout');
    expect(burnout.contextGate, isNotNull);
    expect(burnout.contextGate, contains('مسئولیت'));
  });

  test('response scale is ordered and has five distinct choices', () {
    expect(exploratoryResponseLabels, hasLength(5));
    expect(exploratoryResponseLabels.toSet(), hasLength(5));
  });
}
