// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ahura/main.dart';

// The app intentionally keeps ambient motion active; pumpAndSettle waits forever
// for repeating animations. Advance finite route/interaction animations instead.
Future<void> _pumpUi(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 600));
  await tester.pump();
}

void main() {
  testWidgets('Ahura Persian home and navigation render', (tester) async {
    await tester.pumpWidget(const AhuraApp());

    expect(find.text('اهورا'), findsWidgets);
    expect(find.text('سلام، خوش اومدی 🌱'), findsOneWidget);
    expect(find.text('امروز چه حالی داری؟'), findsOneWidget);
    expect(find.text('خانه'), findsOneWidget);
    expect(find.text('گفتگو'), findsOneWidget);
    expect(find.text('آزمون‌ها'), findsOneWidget);
    expect(find.text('پرونده من'), findsWidgets);
  });

  testWidgets('GAD-7 can be completed and scored', (tester) async {
    await tester.pumpWidget(const AhuraApp());
    await tester.tap(find.text('آزمون‌ها'));
    await _pumpUi(tester);

    await tester.scrollUntilVisible(
      find.text('ارزیابی اضطراب (GAD-7)'), 450,
      scrollable: find.descendant(of: find.byType(Scaffold).last, matching: find.byType(Scrollable)).first,
    );
    expect(find.text('ارزیابی اضطراب (GAD-7)'), findsOneWidget);
    await tester.tap(find.text('ارزیابی اضطراب (GAD-7)'));
    await _pumpUi(tester);

    expect(find.text('پرسش 1 از 7'), findsOneWidget);
    expect(find.text('سؤال بعد'), findsNothing);
    expect(
      find.descendant(of: find.byType(Scaffold).last, matching: find.byType(ListView)),
      findsNothing,
    );
    await tester.tap(find.text('اصلاً').last);
    await tester.pump(const Duration(milliseconds: 300));
    await _pumpUi(tester);
    expect(find.text('پرسش 2 از 7'), findsOneWidget);
    await tester.tap(find.text('بازگشت'));
    await _pumpUi(tester);
    expect(find.text('پرسش 1 از 7'), findsOneWidget);
    await tester.tap(find.text('چند روز').last);
    await tester.pump(const Duration(milliseconds: 300));
    await _pumpUi(tester);
    expect(find.text('پرسش 2 از 7'), findsOneWidget);

    for (var i = 1; i < 7; i++) {
      await tester.tap(find.text('اصلاً').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await _pumpUi(tester);
    }

    expect(find.text('نتیجهٔ ارزیابی تو'), findsOneWidget);
    expect(find.text('حداقل نشانه‌ها'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('PHQ-9 displays safety guidance for a positive item nine response', (tester) async {
    await tester.pumpWidget(const AhuraApp());
    await tester.tap(find.text('آزمون‌ها'));
    await _pumpUi(tester);
    await tester.scrollUntilVisible(
      find.text('ارزیابی خلق (PHQ-9)'), 450,
      scrollable: find.descendant(of: find.byType(Scaffold).last, matching: find.byType(Scrollable)).first,
    );
    await tester.tap(find.text('ارزیابی خلق (PHQ-9)'));
    await _pumpUi(tester);

    for (var i = 0; i < 9; i++) {
      await tester.tap(find.text(i == 8 ? 'چند روز' : 'اصلاً').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await _pumpUi(tester);
    }
    // The final save is awaited before the safety dialog; allow the async
    // secure-storage channel to settle before asserting the follow-up.
    await tester.pump(const Duration(milliseconds: 300));
    await _pumpUi(tester);

    expect(find.text('مهم: پاسخ تو نیازمند توجه و حمایت است'), findsOneWidget);
    expect(find.text('می‌خواهیم مطمئن شویم تنها نمانده‌ای'), findsOneWidget);
    await tester.tap(find.text('بله / مطمئن نیستم'));
    await _pumpUi(tester);
    expect(find.text('لطفاً همین حالا کمک فوری بگیر'), findsOneWidget);
    expect(find.textContaining('خدمات فوریت‌های محل زندگی‌ات'), findsOneWidget);
  });

  testWidgets('assessment page shows clean category cards and related tests', (tester) async {
    await tester.pumpWidget(const AhuraApp());
    await tester.tap(find.text('آزمون‌ها'));
    await _pumpUi(tester);
    expect(find.text('آزمون‌های اهورا'), findsOneWidget);
    expect(find.text('حوزه‌های ارزیابی'), findsOneWidget);
    expect(find.text('پیشرفت من'), findsNothing);
    expect(find.text('۱۸+'), findsNothing);
    await tester.scrollUntilVisible(
      find.text('اضطراب و ترس'),
      350,
      scrollable: find.descendant(of: find.byType(Scaffold).last, matching: find.byType(Scrollable)).first,
    );
    await tester.tap(find.text('اضطراب و ترس'));
    await _pumpUi(tester);
    expect(find.text('نگرانی پایدار'), findsOneWidget);
  });

  testWidgets('assessment tools open without an age confirmation gate', (tester) async {
    await tester.pumpWidget(const AhuraApp());
    await tester.tap(find.text('آزمون‌ها'));
    await _pumpUi(tester);
    await tester.scrollUntilVisible(
      find.text('ارزیابی اضطراب (GAD-7)'),
      450,
      scrollable: find.descendant(of: find.byType(Scaffold).last, matching: find.byType(Scrollable)).first,
    );
    await tester.tap(find.text('ارزیابی اضطراب (GAD-7)'));
    // Mount the destination route first so its restore timeout is created,
    // then advance fake time to let that timeout complete.
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await _pumpUi(tester);
    expect(find.text('مناسب بزرگسالان'), findsNothing);
    expect(find.text('۱۸ سال یا بیشتر'), findsNothing);
    expect(find.text('پرسش 1 از 7'), findsOneWidget);
  });

  testWidgets('assessment sources and rights status are available in the global menu', (tester) async {
    await tester.pumpWidget(const AhuraApp());
    await tester.tap(find.text('آزمون‌ها'));
    await _pumpUi(tester);
    await tester.tap(find.byTooltip('منوی اصلی'));
    await _pumpUi(tester);
    await tester.tap(find.text('منابع علمی و وضعیت مجوزها'));
    await _pumpUi(tester);
    expect(find.text('منابع علمی اهورا'), findsOneWidget);
    expect(find.text('پشتوانه علمی، با ارجاع روشن'), findsOneWidget);
    expect(find.text('اعتبارسنجی فارسی GAD-7'), findsOneWidget);
  });

  testWidgets('exploratory assessment can skip a sensitive question and auto-advance', (tester) async {
    await tester.pumpWidget(const AhuraApp());
    await tester.tap(find.text('آزمون‌ها'));
    await _pumpUi(tester);
    await tester.scrollUntilVisible(find.text('اضطراب و ترس'), 300, scrollable: find.descendant(of: find.byType(Scaffold).last, matching: find.byType(Scrollable)).first);
    await tester.tap(find.text('اضطراب و ترس'));
    await _pumpUi(tester);
    await tester.scrollUntilVisible(find.text('نگرانی پایدار'), 300, scrollable: find.descendant(of: find.byType(Scaffold).last, matching: find.byType(Scrollable)).first);
    await tester.tap(find.text('نگرانی پایدار'));
    await _pumpUi(tester);
    await tester.pump(const Duration(seconds: 2));
    await _pumpUi(tester);
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await _pumpUi(tester);

    expect(find.text('پرسش 1 از 33'), findsOneWidget);
    expect(find.text('بدون پاسخ'), findsOneWidget);
    expect(
      find.descendant(of: find.byType(Scaffold).last, matching: find.byType(ListView)),
      findsNothing,
    );
    await tester.tap(find.text('بدون پاسخ'));
    await tester.pump(const Duration(milliseconds: 300));
    await _pumpUi(tester);
    expect(find.text('پرسش 2 از 33'), findsOneWidget);

  });

  testWidgets('ambient sound starts by default and can be turned off', (tester) async {
    const channel = MethodChannel('ir.ahura.app/assessment_audio');
    final calls = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null));
    await tester.pumpWidget(const AhuraApp());
    await tester.tap(find.text('آزمون‌ها'));
    await _pumpUi(tester);
    await tester.scrollUntilVisible(find.text('اضطراب و ترس'), 300, scrollable: find.descendant(of: find.byType(Scaffold).last, matching: find.byType(Scrollable)).first);
    await tester.tap(find.text('اضطراب و ترس'));
    await _pumpUi(tester);
    await tester.scrollUntilVisible(find.text('نگرانی پایدار'), 300, scrollable: find.descendant(of: find.byType(Scaffold).last, matching: find.byType(Scrollable)).first);
    await tester.tap(find.text('نگرانی پایدار'));
    await _pumpUi(tester);
    // Secure storage may complete asynchronously (or hit its bounded
    // restore timeout in the widget environment) before ambient audio starts.
    await tester.pump(const Duration(seconds: 3));
    await _pumpUi(tester);
    expect(calls, contains('start'));
    expect(find.byTooltip('خاموش‌کردن صدای آرام'), findsOneWidget);
    await tester.tap(find.byTooltip('خاموش‌کردن صدای آرام'));
    await _pumpUi(tester);
    expect(calls, contains('stop'));
  });
}
