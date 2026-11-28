import 'package:flutter_test/flutter_test.dart';
import 'package:ahura/main.dart';

void main() {
  testWidgets('Ahura Persian home and navigation render', (tester) async {
    await tester.pumpWidget(const AhuraApp());

    expect(find.text('اهورا'), findsWidgets);
    expect(find.text('سلام، خوش اومدی 🌱'), findsOneWidget);
    expect(find.text('امروز چه حالی داری؟'), findsOneWidget);
    expect(find.text('خانه'), findsOneWidget);
    expect(find.text('گفتگو'), findsOneWidget);
    expect(find.text('آزمون‌ها'), findsOneWidget);
    expect(find.text('پرونده من'), findsOneWidget);
  });
}
