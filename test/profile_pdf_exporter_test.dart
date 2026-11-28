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
}
