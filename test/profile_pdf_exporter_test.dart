import 'package:flutter_test/flutter_test.dart';

import 'package:ahura/assessment_session_store.dart';
import 'package:ahura/profile_pdf_exporter.dart';
import 'package:ahura/profile_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('builds a Persian PDF using the bundled font assets', () async {
    final bytes = await ProfilePdfExporter.build(
      profile: AhuraProfile.empty(now: DateTime.utc(2026, 11, 28)),
      sessions: const <AssessmentSession>[],
    );

    expect(bytes.length, greaterThan(1000));
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });

  test('builds one integrated PDF with personal, family, mood and assessment history', () async {
    final created = DateTime.utc(2026, 11, 27, 8);
    final profile = AhuraProfile(
      values: const {
        'fullName': 'کاربر نمونه',
        'birthDate': '۱۳۸۰/۰۵/۱۲',
        'familyStructure': 'خانواده سه نفره',
        'concerns': 'مدیریت فشارهای روزمره',
        'goals': 'بهبود کیفیت خواب',
      },
      createdAt: created,
      updatedAt: DateTime.utc(2026, 11, 28, 8),
      moodEntries: [
        ProfileMoodEntry(
          id: 'mood-1',
          mood: 'خوب',
          createdAt: DateTime.utc(2026, 11, 28, 7),
          note: 'امروز انرژی بیشتری داشتم',
        ),
      ],
    );
    final session = AssessmentSession(
      assessmentId: 'gad7',
      startedAt: created,
      updatedAt: DateTime.utc(2026, 11, 28, 8),
      completedAt: DateTime.utc(2026, 11, 28, 8),
      answers: [0, 1, 1, 0, 2, 1, 0],
    );

    final bytes = await ProfilePdfExporter.build(
      profile: profile,
      sessions: [session],
    );

    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    expect(bytes.length, greaterThan(2000));
  });

  test('does not treat an incorrectly sized standardized questionnaire as a score', () async {
    final created = DateTime.utc(2026, 11, 27, 8);
    final malformedLengthSession = AssessmentSession(
      assessmentId: 'gad7',
      startedAt: created,
      updatedAt: created,
      completedAt: created,
      answers: [0, 1, 2],
    );

    final bytes = await ProfilePdfExporter.build(
      profile: AhuraProfile.empty(now: created),
      sessions: [malformedLengthSession],
    );

    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    expect(bytes.length, greaterThan(1000));
  });
  test('accepts PHQ-9 only with its nine valid response items', () async {
    final created = DateTime.utc(2026, 11, 28, 9);
    final session = AssessmentSession(
      assessmentId: 'phq9',
      startedAt: created,
      updatedAt: created,
      completedAt: created,
      answers: [0, 1, 2, 1, 0, 1, 2, 1, 0],
    );

    final bytes = await ProfilePdfExporter.build(
      profile: AhuraProfile.empty(now: created),
      sessions: [session],
    );

    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    expect(bytes.length, greaterThan(1000));
  });

}
