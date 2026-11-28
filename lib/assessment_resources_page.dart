// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const _resourceInk = Color(0xFF173B4B);
const _resourceTeal = Color(0xFF317E7A);
const _resourceMuted = Color(0xFF82949A);
const _resourceLine = Color(0xFFE8EEEC);

class _AssessmentResource {
  const _AssessmentResource({
    required this.category,
    required this.title,
    required this.reference,
    required this.url,
    required this.note,
    required this.rights,
  });
  final String category;
  final String title;
  final String reference;
  final String url;
  final String note;
  final String rights;
}

const _resources = <_AssessmentResource>[
  _AssessmentResource(category:'اضطراب و ترس',title:'اعتبارسنجی فارسی GAD-7',reference:'مطالعه جامعه ایرانی، ۲۰۲۵؛ DOI: 10.46469/mq.2025.65.3.5',url:'https://doi.org/10.46469/mq.2025.65.3.5',note:'شواهد روان‌سنجی فارسی؛ متن ترجمه و شرایط استفاده دیجیتال باید با نسخه دقیق تطبیق داده شود.',rights:'وضعیت حقوق ابزار: نیازمند ثبت نسخه و بررسی نهایی'),
  _AssessmentResource(category:'اضطراب و ترس',title:'نسخه فارسی SPIN',reference:'مطالعه روان‌سنجی ایرانی',url:'https://pmc.ncbi.nlm.nih.gov/articles/PMC7325092/',note:'شواهد فارسی برای اضطراب اجتماعی؛ محدودیت نمونه و حق بازتولید باید بررسی شود.',rights:'مجوز استفاده دیجیتال: نیازمند تأیید'),
  _AssessmentResource(category:'اضطراب و ترس',title:'حساسیت اضطرابی ASI-3 فارسی',reference:'PubMed: 31644692',url:'https://pubmed.ncbi.nlm.nih.gov/31644692/',note:'مطالعه ایرانی روی دانشجویان؛ تعمیم به همه بزرگسالان نیازمند احتیاط است.',rights:'مجوز استفاده دیجیتال: نیازمند تأیید'),
  _AssessmentResource(category:'افسردگی و خلق',title:'PHQ-9 و راهنمای ارزیابی',reference:'American Psychological Association',url:'https://www.apa.org/depression-guideline/assessment',note:'PHQ-9 در منبع APA در مالکیت عمومی معرفی شده؛ نسخه فارسی و شیوه نمایش دیجیتال باید جداگانه بررسی شوند.',rights:'ابزار: مالکیت عمومی طبق منبع؛ ترجمه فارسی نیازمند تطبیق'),
  _AssessmentResource(category:'افسردگی و خلق',title:'تفکر تکرارشونده RTQ',reference:'PubMed: 33760430',url:'https://pubmed.ncbi.nlm.nih.gov/33760430/',note:'منبع نسخه فارسی و ساختار نسخه‌های کوتاه و بلند؛ ابزار فرایندی است و نباید معادل مقیاس افسردگی معرفی شود.',rights:'مجوز و نسخه دقیق: نیازمند تأیید'),
  _AssessmentResource(category:'استرس و فرسودگی',title:'DASS-21 و اطلاعات رسمی استفاده',reference:'وب‌سایت رسمی DASS',url:'https://dass.psy.unsw.edu.au/DASSFAQ.htm',note:'ابزار سه‌حوزه‌ای؛ به دلیل همپوشانی با اضطراب و خلق، باید جایگاه آن در باتری ارزیابی توجیه شود.',rights:'طبق FAQ رسمی، ابزار در مالکیت عمومی معرفی شده؛ نسخه فارسی باید بررسی شود'),
  _AssessmentResource(category:'استرس و فرسودگی',title:'اعتبارسنجی فارسی BAT',reference:'BMC Public Health, 2024; DOI: 10.1186/s12889-024-19314-y',url:'https://doi.org/10.1186/s12889-024-19314-y',note:'شواهد فارسی در زمینه معلمان/محیط کار؛ فقط برای زیرگروه واجد شرایط قابل بررسی است.',rights:'مجوز تجاری و استفاده دیجیتال: نیازمند تأیید'),
  _AssessmentResource(category:'روابط عاطفی و بین‌فردی',title:'پرسش‌نامه سبک دلبستگی فارسی',reference:'نمونه ۷۳۰ بزرگسال در اصفهان',url:'https://pmc.ncbi.nlm.nih.gov/articles/PMC4242984/',note:'پژوهش برخی محدودیت‌های ساختاری و نیاز به بازبینی بعضی آیتم‌ها را گزارش کرده است.',rights:'مجوز و نسخه دقیق: نیازمند تأیید'),
  _AssessmentResource(category:'روابط عاطفی و بین‌فردی',title:'Adult Disorganized Attachment فارسی',reference:'Frontiers in Psychology, 2025',url:'https://pmc.ncbi.nlm.nih.gov/articles/PMC12137351/',note:'مطالعه روی نمونه دانشجویی ۱۷ تا ۳۶ سال؛ برای جمعیت عمومی باید دامنه تعمیم روشن باشد.',rights:'مجوز استفاده دیجیتال: نیازمند تأیید'),
  _AssessmentResource(category:'روابط عاطفی و بین‌فردی',title:'Mentalization Scale فارسی',reference:'نمونه‌های بزرگسال غیربالینی ۴۵۰ و ۴۴۵ نفر',url:'https://pmc.ncbi.nlm.nih.gov/articles/PMC10454271/',note:'شواهد اولیه برای ذهنی‌سازی خود، دیگری و انگیزه ذهنی‌سازی.',rights:'مجوز و نسخه دقیق: نیازمند تأیید'),
  _AssessmentResource(category:'عزت‌نفس و خودشناسی',title:'اعتبارسنجی فارسی مقیاس عزت‌نفس روزنبرگ',reference:'PLOS ONE, 2025; PMID: 41396887',url:'https://pubmed.ncbi.nlm.nih.gov/41396887/',note:'مطالعه روی ۵۳۳ بزرگسال؛ مدل دو عاملی گزارش شده و محدودیت نمونه باید در تفسیر لحاظ شود.',rights:'مجوز ترجمه/بازتولید: نیازمند بررسی'),
  _AssessmentResource(category:'تنظیم هیجان',title:'CERQ-P-short فارسی',reference:'Journal of Psychiatric Research, 2024; PMID: 38096672',url:'https://pubmed.ncbi.nlm.nih.gov/38096672/',note:'مطالعه بزرگ ۱٬۸۲۵ نفری؛ منبع صاحب حق، استفاده تجاری را نیازمند اجازه معرفی کرده است.',rights:'استفاده تجاری: نیازمند اجازه کتبی'),
  _AssessmentResource(category:'تنظیم هیجان',title:'Mentalized Affectivity Scale فارسی',reference:'Brain and Behavior, 2025; DOI: 10.1002/brb3.70880',url:'https://doi.org/10.1002/brb3.70880',note:'مطالعه ۹۲۳ بزرگسال؛ ساختار چهارعاملی فارسی با ساختار اصلی تفاوت دارد.',rights:'مجوز و نسخه دقیق: نیازمند تأیید'),
  _AssessmentResource(category:'خواب و انرژی',title:'Insomnia Severity Index فارسی',reference:'PubMed: 23912857',url:'https://pubmed.ncbi.nlm.nih.gov/23912857/',note:'مطالعه روی مراجعان کلینیک خواب؛ تعمیم به جمعیت عمومی باید با احتیاط باشد.',rights:'مجوز و نسخه دقیق: نیازمند تأیید'),
  _AssessmentResource(category:'خواب و انرژی',title:'Sleep Hygiene Index فارسی',reference:'نمونه جمعیتی ۱٬۲۸۰ نفر',url:'https://pmc.ncbi.nlm.nih.gov/articles/PMC5097828/',note:'شواهد فارسی برای عادت‌های مرتبط با خواب و بهداشت خواب.',rights:'مجوز و نسخه دقیق: نیازمند تأیید'),
  _AssessmentResource(category:'تمرکز و عملکرد شناختی',title:'PEACE؛ شناخت و عملکرد اجرایی سالمندان',reference:'مطالعه ابزار فارسی ۱۴ آیتمی',url:'https://pmc.ncbi.nlm.nih.gov/articles/PMC4700904/',note:'ابزار برای سالمندان و اجرای مصاحبه‌گر آموزش‌دیده معرفی شده؛ مناسب خوداجرایی عمومی فرض نمی‌شود.',rights:'کاربرد محدود به جمعیت هدف؛ مجوز نیازمند بررسی'),
  _AssessmentResource(category:'تجربه‌های دشوار و تروما',title:'Global Psychotrauma Screen فارسی',reference:'اعتبارسنجی و انطباق فرهنگی در ایران',url:'https://pmc.ncbi.nlm.nih.gov/articles/PMC9873548/',note:'غربالگری چندبعدی پیامدهای تجربه‌های بالقوه آسیب‌زا؛ اجرای حساس به تروما ضروری است.',rights:'مجوز و پروتکل ایمنی: نیازمند تأیید'),
  _AssessmentResource(category:'سوگ و تغییرات زندگی',title:'PG-13-R فارسی',reference:'مطالعه ۳۴۷ فرد سوگوار ایرانی',url:'https://pubmed.ncbi.nlm.nih.gov/37052287/',note:'برای بررسی سوگ طولانی‌مدت؛ نباید واکنش طبیعی سوگ را به‌تنهایی آسیب‌شناختی جلوه دهد.',rights:'مجوز و نسخه دقیق: نیازمند تأیید'),
  _AssessmentResource(category:'تصویر بدنی و رفتارهای خوردن',title:'EAT-26 و Body Appreciation Scale فارسی',reference:'منبع روان‌سنجی و شواهد ایرانی',url:'https://pmc.ncbi.nlm.nih.gov/articles/PMC13319448/',note:'ابزار غربالگری و سنجش تصویر بدنی؛ تشخیص اختلال خوردن از آن صادر نمی‌شود.',rights:'مجوز هر ابزار جداگانه نیازمند بررسی'),
  _AssessmentResource(category:'تاب‌آوری و رشد فردی',title:'K10/K6 و ترجمه‌های رسمی',reference:'منبع رسمی Ronald C. Kessler',url:'https://rckessler.scholars.harvard.edu/k10-and-k6-scales',note:'استفاده رایگان با ارجاع اعلام شده؛ نسخه فارسی قابل دسترسی باید از نظر خوداجرا/مصاحبه‌گر بودن تطبیق داده شود.',rights:'طبق منبع سازنده: رایگان با ارجاع؛ نسخه فارسی نیازمند تطبیق'),
  _AssessmentResource(category:'تاب‌آوری و رشد فردی',title:'MSPSS؛ حمایت اجتماعی ادراک‌شده',reference:'منبع رسمی نویسنده Gregory Zimet',url:'https://gzimet.wixsite.com/mspss',note:'ابزار حمایت اجتماعی؛ سازه آن با تاب‌آوری یا سلامت عمومی یکسان نیست.',rights:'طبق منبع نویسنده: رایگان با ارجاع؛ ترجمه فارسی باید بررسی شود'),
];

class AssessmentResourcesPage extends StatelessWidget {
  const AssessmentResourcesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final grouped = <String, List<_AssessmentResource>>{};
    for (final item in _resources) {
      grouped.putIfAbsent(item.category, () => []).add(item);
    }
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9F8),
      appBar: AppBar(
        title: const Text('منابع علمی اهورا', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
        backgroundColor: const Color(0xFFF7F9F8),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF173B4B), Color(0xFF317E7A)]),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.menu_book_rounded, color: Colors.white, size: 25),
              SizedBox(height: 10),
              Text('پشتوانه علمی، با ارجاع روشن', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w900)),
              SizedBox(height: 6),
              Text('این فهرست منابع پژوهشی مورد بررسی اهوراست. وجود یک مقاله به معنی تأیید نهایی ابزار یا مجوز بازتولید آن نیست.',
                style: TextStyle(color: Color(0xFFE1F1EF), fontSize: 10, height: 1.8)),
            ]),
          ),
          const SizedBox(height: 13),
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(color: const Color(0xFFFFF3E3), borderRadius: BorderRadius.circular(15)),
            child: const Text('وضعیت مجوزها باید پیش از انتشار عمومی هر ابزار ثبت و تأیید شود. این بخش میان شواهد علمی و اجازه حقوقی استفاده تفاوت قائل می‌شود.',
              style: TextStyle(color: Color(0xFF80551D), fontSize: 10, height: 1.8)),
          ),
          const SizedBox(height: 12),
          for (final entry in grouped.entries) ...[
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 5),
              child: Text(entry.key, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: _resourceInk)),
            ),
            for (final item in entry.value)
              Card(
                margin: const EdgeInsets.only(bottom: 8),
                elevation: 0,
                color: Colors.white,
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: _resourceLine),
                ),
                child: ExpansionTile(
                  tilePadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 3),
                  childrenPadding: const EdgeInsets.fromLTRB(13, 0, 13, 13),
                  title: Text(item.title, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: _resourceInk)),
                  subtitle: Text(item.reference, style: const TextStyle(fontSize: 8, color: _resourceMuted)),
                  children: [
                    Align(alignment: Alignment.centerRight, child: Text(item.note, style: const TextStyle(fontSize: 10, height: 1.8, color: _resourceInk))),
                    const SizedBox(height: 7),
                    Align(alignment: Alignment.centerRight, child: Text(item.rights, style: const TextStyle(fontSize: 9, height: 1.7, color: _resourceTeal, fontWeight: FontWeight.w700))),
                    const SizedBox(height: 8),
                    Row(children: [
                      const Icon(Icons.link_rounded, size: 14, color: _resourceMuted),
                      const SizedBox(width: 5),
                      Expanded(child: SelectableText(item.url, style: const TextStyle(fontSize: 8, color: _resourceMuted))),
                      IconButton(
                        tooltip: 'کپی پیوند منبع',
                        visualDensity: VisualDensity.compact,
                        onPressed: () async {
                          await Clipboard.setData(ClipboardData(text: item.url));
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('پیوند منبع کپی شد.')));
                          }
                        },
                        icon: const Icon(Icons.copy_rounded, size: 16, color: _resourceTeal),
                      ),
                    ]),
                  ],
                ),
              ),
          ],
          const SizedBox(height: 8),
          const Text('ارجاع علمی و وضعیت حقوقی هر ابزار باید در پرونده فنی همان نسخه نیز نگهداری شود. منابع این فهرست در تاریخ بازبینی پروژه ثبت شده‌اند.',
            style: TextStyle(fontSize: 9, height: 1.8, color: _resourceMuted)),
        ],
      ),
    );
  }
}
