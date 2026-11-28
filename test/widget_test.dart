import 'package:flutter_test/flutter_test.dart';
import 'package:ahura/main.dart';

void main() {
  testWidgets('Ahura home renders core navigation and welcome content', (tester) async {
    await tester.pumpWidget(const AhuraApp());
    expect(find.text('اهورا'), findsWidgets);
    expect(find.text('شناخت، آگاهی، رشد'), findsOneWidget);
    expect(find.text('گفت‌وگو'), findsOneWidget);
    expect(find.text('آزمون‌ها'), findsOneWidget);
  });
}
