import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:persian_pdf_fixer/persian_pdf_fixer.dart';

import 'assessment_catalog.dart';
import 'assessment_exploratory_bank.dart';
import 'assessment_session_store.dart';
import 'profile_service.dart';

class ProfilePdfExporter {
  static Future<Uint8List> build({
    required AhuraProfile profile,
    required List<AssessmentSession> sessions,
  }) async {
    final regularData = await rootBundle.load('assets/fonts/NotoKufiArabic-Regular.ttf');
    final boldData = await rootBundle.load('assets/fonts/NotoKufiArabic-Bold.ttf');
    final latinData = await rootBundle.load('assets/fonts/DejaVuSans.ttf');
    final regular = pw.Font.ttf(regularData);
    final bold = pw.Font.ttf(boldData);
    final shapedRegular = ShapedFont.fromBytes(regularData.buffer.asUint8List(regularData.offsetInBytes, regularData.lengthInBytes), name: 'NotoKufiArabic Regular');
    final shapedBold = ShapedFont.fromBytes(boldData.buffer.asUint8List(boldData.offsetInBytes, boldData.lengthInBytes), name: 'NotoKufiArabic Bold');
    final shapedLatin = ShapedFont.fromBytes(latinData.buffer.asUint8List(latinData.offsetInBytes, latinData.lengthInBytes), name: 'DejaVu Sans fallback');
    try {
    final theme = pw.ThemeData.withFont(base: regular, bold: bold);
    final document = pw.Document(
      title: 'پرونده جامع روان‌شناختی اهورا',
      author: 'اهورا',
      subject: 'پرونده شخصی و گزارش ارزیابی‌های ثبت‌شده',
    );

    final orderedSessions = List<AssessmentSession>.from(sessions)
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    final completedCount = orderedSessions.where((item) => item.isCompleted).length;

    document.addPage(
      pw.MultiPage(
        pageTheme: pw.PageTheme(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.fromLTRB(38, 42, 38, 48),
          theme: theme,
          textDirection: pw.TextDirection.rtl,
        ),
        header: (context) => pw.Container(
          padding: const pw.EdgeInsets.only(bottom: 9),
          decoration: const pw.BoxDecoration(
            border: pw.Border(bottom: pw.BorderSide(color: PdfColor.fromInt(0xFFE2EAE8))),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              PersianText('اهورا', font: shapedBold, fallbackFonts: [shapedLatin], fontSize: 9, color: const PdfColor.fromInt(0xFF174E59)),
              PersianText('پرونده محرمانه صاحب پرونده', font: shapedRegular, fallbackFonts: [shapedLatin], fontSize: 8, color: const PdfColor.fromInt(0xFF82949A)),
            ],
          ),
        ),
        footer: (context) => pw.Container(
          alignment: pw.Alignment.center,
          padding: const pw.EdgeInsets.only(top: 8),
          child: PersianText('صفحه ' + context.pageNumber.toString() + ' از ' + context.pagesCount.toString(), font: shapedRegular, fallbackFonts: [shapedLatin], fontSize: 8, color: const PdfColor.fromInt(0xFF82949A), align: PersianTextAlign.center),
        ),
        build: (context) => [
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.all(20),
            decoration: pw.BoxDecoration(
              color: const PdfColor.fromInt(0xFF174E59),
              borderRadius: pw.BorderRadius.circular(16),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                PersianText('پرونده جامع روان‌شناختی', font: shapedBold, fallbackFonts: [shapedLatin], fontSize: 22, color: PdfColors.white),
                pw.SizedBox(height: 7),
                PersianText('گزارش یکپارچه اطلاعات فردی، سوابق و ارزیابی‌های ثبت‌شده', font: shapedRegular, fallbackFonts: [shapedLatin], fontSize: 10, color: const PdfColor.fromInt(0xFFDCEEEA)),
                pw.SizedBox(height: 15),
                PersianText(profile.value('fullName').isEmpty ? 'صاحب پرونده: نام ثبت نشده' : 'صاحب پرونده: ' + profile.value('fullName'), font: shapedBold, fallbackFonts: [shapedLatin], fontSize: 12, color: PdfColors.white),
                pw.SizedBox(height: 4),
                PersianText('تاریخ تهیه: ' + _date(DateTime.now()), font: shapedRegular, fallbackFonts: [shapedLatin], fontSize: 9, color: PdfColors.white),
              ],
            ),
          ),
          pw.SizedBox(height: 18),
          _sectionTitle('خلاصه تخصصی پرونده', shapedBold, shapedLatin),
          pw.Container(
            padding: const pw.EdgeInsets.all(14),
            decoration: pw.BoxDecoration(
              color: const PdfColor.fromInt(0xFFF1F6F4),
              borderRadius: pw.BorderRadius.circular(12),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                _summaryRow('تکمیل اطلاعات پایه', profile.completionPercentWithAvatar(hasAvatar: true).toString() + ' درصد', shapedRegular, shapedBold, shapedLatin),
                _summaryRow('فیلدهای تکمیل‌شده', profile.filledFieldCount.toString(), shapedRegular, shapedBold, shapedLatin),
                _summaryRow('ارزیابی‌های ثبت‌شده', orderedSessions.length.toString(), shapedRegular, shapedBold, shapedLatin),
                _summaryRow('ارزیابی‌های تکمیل‌شده', completedCount.toString(), shapedRegular, shapedBold, shapedLatin),
                _summaryRow('ثبت‌های حال روزانه', profile.moodEntries.length.toString(), shapedRegular, shapedBold, shapedLatin),
                _summaryRow('آخرین به‌روزرسانی پرونده', _date(profile.updatedAt), shapedRegular, shapedBold, shapedLatin),
              ],
            ),
          ),
          pw.SizedBox(height: 12),
          _sectionTitle('جمع‌بندی قابل فهم برای صاحب پرونده', shapedBold, shapedLatin),
          _paragraph(_personalSummary(profile, orderedSessions), shapedRegular, shapedLatin),
          _sectionTitle('مرور سریع برای متخصص', shapedBold, shapedLatin),
          _paragraph(
            'این خلاصه فقط بازتاب اطلاعاتی است که صاحب پرونده وارد کرده یا در اپلیکیشن ثبت شده‌اند. '
            'این سند تشخیص بالینی، نظر درمانگر یا جایگزین مصاحبه و ارزیابی تخصصی نیست.',
            shapedRegular,
            shapedLatin,
          ),
          if (profile.value('concerns').isNotEmpty)
            _detailCard('دغدغه‌های بیان‌شده', profile.value('concerns'), shapedRegular, shapedBold, shapedLatin),
          if (profile.value('goals').isNotEmpty)
            _detailCard('اهداف شخصی', profile.value('goals'), shapedRegular, shapedBold, shapedLatin),
          if (profile.value('strengths').isNotEmpty)
            _detailCard('توانمندی‌های خوداظهاری', profile.value('strengths'), shapedRegular, shapedBold, shapedLatin),
          pw.SizedBox(height: 12),
          _sectionTitle('فهرست بخش‌های پرونده', shapedBold, shapedLatin),
          _paragraph('۱. مشخصات و اطلاعات شخصی\n۲. خانواده و شرایط زندگی\n۳. شناخت فردی و سوابق خوداظهاری\n۴. اهداف و مسیر رشد\n۵. ثبت‌های حال روزانه\n۶. سوابق ارزیابی‌ها و پاسخ‌های ذخیره‌شده', shapedRegular, shapedLatin),
          pw.NewPage(),
          _sectionTitle('اطلاعات تفصیلی پرونده', shapedBold, shapedLatin),
          for (final section in profileSections)
            if (section.fields.any((field) => profile.value(field.key).isNotEmpty)) ...[
              pw.SizedBox(height: 9),
              _sectionTitle(section.title, shapedBold, shapedLatin),
              for (final field in section.fields)
                if (profile.value(field.key).isNotEmpty)
                  _detailCard(field.label, profile.value(field.key), shapedRegular, shapedBold, shapedLatin),
            ],
          pw.SizedBox(height: 14),
          _sectionTitle('ثبت‌های حال و احوال', shapedBold, shapedLatin),
          if (profile.moodEntries.isEmpty)
            _paragraph('هنوز ثبت روزانه‌ای در پرونده ذخیره نشده است.', shapedRegular, shapedLatin)
          else
            for (final entry in profile.moodEntries.take(100))
              _detailCard(
                entry.mood + ' • ' + _date(entry.createdAt),
                entry.note.isEmpty ? 'یادداشت تکمیلی ثبت نشده است.' : entry.note,
                shapedRegular,
                shapedBold,
                shapedLatin,
              ),
          pw.NewPage(),
          _sectionTitle('سوابق آزمون‌ها و ارزیابی‌ها', shapedBold, shapedLatin),
          _paragraph(
            'نمره‌ها و پاسخ‌ها عیناً از نشست‌های ذخیره‌شده در برنامه استخراج شده‌اند. '
            'پرسش‌های اکتشافی اختصاصی اهورا ابزار استاندارد یا اعتبارسنجی‌شده محسوب نمی‌شوند؛ '
            'نمره آن‌ها صرفاً شاخص توصیفی پاسخ‌هاست.',
            shapedRegular,
            shapedLatin,
          ),
          if (orderedSessions.isEmpty)
            _paragraph('هیچ سابقه ارزیابی ذخیره‌شده‌ای در این دستگاه پیدا نشد.', shapedRegular, shapedLatin),
          for (final session in orderedSessions)
            _assessmentCard(session, shapedRegular, shapedBold, shapedLatin),
          pw.SizedBox(height: 14),
          _sectionTitle('توضیح درباره منشأ اطلاعات', shapedBold, shapedLatin),
          _paragraph(
            'اطلاعات فردی، خانوادگی، علایق، دغدغه‌ها و اهداف بر اساس خوداظهاری صاحب پرونده است. '
            'ثبت‌های روزانه بر اساس انتخاب‌های ثبت‌شده در اپ هستند. نتایج ارزیابی‌ها از پاسخ‌های ذخیره‌شده محاسبه یا بازخوانی شده‌اند. '
            'هیچ داده‌ای در این گزارش به‌عنوان تشخیص قطعی یا ارزیابی حضوری متخصص معرفی نمی‌شود.',
            shapedRegular,
            shapedLatin,
          ),
          pw.SizedBox(height: 10),
          pw.Container(
            padding: const pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: const PdfColor.fromInt(0xFFD8E5E1)),
              borderRadius: pw.BorderRadius.circular(10),
            ),
            child: PersianText(
              'محرمانگی: این فایل ممکن است شامل اطلاعات حساس شخصی و روان‌شناختی باشد. صاحب پرونده مسئول انتخاب محل نگهداری و اشخاص دریافت‌کننده آن است. پیش از ارسال، محتوای فایل را بازبینی کنید.',
              font: shapedRegular, fallbackFonts: [shapedLatin], fontSize: 8, color: const PdfColor.fromInt(0xFF52636A), lineHeight: 11,
            ),
          ),
        ],
      ),
    );

    return await document.save();
    } finally {
      shapedRegular.dispose();
      shapedBold.dispose();
      shapedLatin.dispose();
    }
  }

  static Future<void> share({
    required AhuraProfile profile,
    required List<AssessmentSession> sessions,
  }) async {
    final bytes = await build(profile: profile, sessions: sessions);
    await Printing.sharePdf(
      bytes: bytes,
      filename: 'ahura-psychological-record.pdf',
      subject: 'پرونده جامع روان‌شناختی',
      body: 'پرونده جامع تهیه‌شده از اطلاعات ثبت‌شده در اهورا',
    );
  }

  static String _personalSummary(
    AhuraProfile profile,
    List<AssessmentSession> sessions,
  ) {
    final totalFields = profileSections
        .fold<int>(0, (count, section) => count + section.fields.length);
    final completedSessions = sessions.where((item) => item.isCompleted).length;
    final parts = <String>[
      'این گزارش بر اساس اطلاعاتی تهیه شده که خودت در اهورا ثبت کرده‌ای. '
          'مطالب آن بازتاب تجربه‌ها و پاسخ‌های ثبت‌شده است و تشخیص روان‌شناختی محسوب نمی‌شود.',
      'تا زمان تهیه گزارش، ${profile.filledFieldCount} مورد از $totalFields فیلد پرونده تکمیل شده، '
          '${profile.moodEntries.length} ثبت حال روزانه و ${sessions.length} سابقه ارزیابی در دستگاه وجود دارد؛ '
          '$completedSessions ارزیابی تکمیل شده است.',
    ];
    final concerns = profile.value('concerns').trim();
    if (concerns.isNotEmpty) {
      parts.add('دغدغه‌ای که خودت در پرونده نوشته‌ای: $concerns');
    }
    final goals = profile.value('goals').trim();
    if (goals.isNotEmpty) {
      parts.add('هدفی که برای خودت ثبت کرده‌ای: $goals');
    }
    if (profile.moodEntries.isNotEmpty) {
      final latest = List<ProfileMoodEntry>.from(profile.moodEntries)
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      parts.add(
        'آخرین حال ثبت‌شده «${latest.first.mood}» در تاریخ ${_date(latest.first.createdAt)} است.',
      );
    }
    return parts.join('\n\n');
  }

  static pw.Widget _sectionTitle(String title, ShapedFont boldFont, ShapedFont latinFallback) => pw.Container(
        width: double.infinity,
        margin: const pw.EdgeInsets.only(bottom: 8, top: 5),
        padding: const pw.EdgeInsets.only(bottom: 5),
        decoration: const pw.BoxDecoration(
          border: pw.Border(bottom: pw.BorderSide(color: PdfColor.fromInt(0xFF55B7A9), width: 1.2)),
        ),
        child: PersianText(title, font: boldFont, fallbackFonts: [latinFallback], fontSize: 13, color: const PdfColor.fromInt(0xFF173B4B)),
      );

  static pw.Widget _summaryRow(String label, String value, ShapedFont regularFont, ShapedFont boldFont, ShapedFont latinFallback) => pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 3),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Expanded(child: PersianText(label, font: regularFont, fallbackFonts: [latinFallback], fontSize: 9, color: const PdfColor.fromInt(0xFF52636A))),
            PersianText(value, font: boldFont, fallbackFonts: [latinFallback], fontSize: 9, color: const PdfColor.fromInt(0xFF174E59)),
          ],
        ),
      );

  static pw.Widget _paragraph(String text, ShapedFont regularFont, ShapedFont latinFallback) => pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 8),
        child: PersianText(text, font: regularFont, fallbackFonts: [latinFallback], fontSize: 9, lineHeight: 12, color: const PdfColor.fromInt(0xFF52636A)),
      );

  static pw.Widget _detailCard(String title, String value, ShapedFont regularFont, ShapedFont boldFont, ShapedFont latinFallback) => pw.Container(
        width: double.infinity,
        margin: const pw.EdgeInsets.only(bottom: 7),
        padding: const pw.EdgeInsets.all(10),
        decoration: pw.BoxDecoration(
          color: const PdfColor.fromInt(0xFFF7F9F8),
          borderRadius: pw.BorderRadius.circular(8),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            PersianText(title, font: boldFont, fallbackFonts: [latinFallback], fontSize: 9, color: const PdfColor.fromInt(0xFF174E59)),
            pw.SizedBox(height: 4),
            PersianText(value, font: regularFont, fallbackFonts: [latinFallback], fontSize: 9, lineHeight: 12, color: const PdfColor.fromInt(0xFF263B43)),
          ],
        ),
      );

  static pw.Widget _assessmentCard(AssessmentSession session, ShapedFont regularFont, ShapedFont boldFont, ShapedFont latinFallback) {
    final title = _assessmentTitle(session.assessmentId);
    final bank = _findBank(session.assessmentId);
    final answers = session.answers;
    String? score;
    if (session.isCompleted && bank != null && answers.every((answer) => answer != null)) {
      score = bank.scoreForResponses(answers.cast<int>()).toString() + ' از ' + bank.maximumScore.toString();
    } else if (session.isCompleted &&
        ((session.assessmentId == 'gad7' && answers.length == 7) ||
            (session.assessmentId == 'phq9' && answers.length == 9)) &&
        answers.every((answer) => answer != null && answer >= 0 && answer <= 3)) {
      final total = answers.fold<int>(0, (sum, answer) => sum + (answer ?? 0));
      score = total.toString() + ' از ' +
          ((session.assessmentId == 'gad7' ? 7 : 9) * 3).toString();
    }
    final responseLabels = session.assessmentId == 'gad7' || session.assessmentId == 'phq9'
        ? const ['اصلاً', 'چند روز', 'بیش از نیمی از روزها', 'تقریباً هر روز']
        : exploratoryResponseLabels;

    return pw.Container(
      width: double.infinity,
      margin: const pw.EdgeInsets.only(bottom: 10),
      padding: const pw.EdgeInsets.all(11),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: const PdfColor.fromInt(0xFFE2EAE8)),
        borderRadius: pw.BorderRadius.circular(9),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          PersianText(title, font: boldFont, fallbackFonts: [latinFallback], fontSize: 10, color: const PdfColor.fromInt(0xFF174E59)),
          pw.SizedBox(height: 4),
          PersianText('وضعیت: ' + (session.isCompleted ? 'تکمیل‌شده' : 'در حال تکمیل') + '  |  آخرین تغییر: ' + _date(session.updatedAt), font: regularFont, fallbackFonts: [latinFallback], fontSize: 8, color: const PdfColor.fromInt(0xFF64777D)),
          if (score != null)
            pw.Padding(
              padding: const pw.EdgeInsets.only(top: 4, bottom: 4),
              child: PersianText('نمره ثبت‌شده: ' + score + (bank == null ? '' : ' • شاخص توصیفی اکتشافی'), font: boldFont, fallbackFonts: [latinFallback], fontSize: 8, color: const PdfColor.fromInt(0xFF174E59)),
            ),
          pw.SizedBox(height: 5),
          for (var index = 0; index < answers.length; index++)
            pw.Padding(
              padding: const pw.EdgeInsets.symmetric(vertical: 2),
              child: PersianText(
                _answerLabel(bank, index) + ': ' +
                    (answers[index] == null
                        ? 'بی‌پاسخ'
                        : answers[index]! < responseLabels.length
                            ? responseLabels[answers[index]!]
                            : 'پاسخ ثبت‌شده'),
                font: regularFont, fallbackFonts: [latinFallback], fontSize: 8, lineHeight: 10, color: const PdfColor.fromInt(0xFF52636A),
              ),
            ),
        ],
      ),
    );
  }

  static String _answerLabel(ExploratoryAssessment? bank, int index) {
    if (bank != null && index < bank.items.length) {
      return (index + 1).toString() + '. ' + bank.items[index];
    }
    return 'پاسخ سؤال ' + (index + 1).toString();
  }

  static ExploratoryAssessment? _findBank(String id) {
    for (final item in ahuraExploratoryAssessments) {
      if (item.id == id) return item;
    }
    return null;
  }

  static String _assessmentTitle(String id) {
    if (id == 'gad7') return 'ارزیابی اضطراب (GAD-7)';
    if (id == 'phq9') return 'ارزیابی خلق (PHQ-9)';
    final bank = _findBank(id);
    if (bank != null) return bank.title;
    for (final category in completeAssessmentCatalog) {
      for (final assessment in category.assessments) {
        if (assessment.id == id) return assessment.title;
      }
    }
    return 'ارزیابی ثبت‌شده: ' + id;
  }

  static String _date(DateTime date) {
    final local = date.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    return local.year.toString() + '/' + month + '/' + day;
  }
}
