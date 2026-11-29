// The app remains on Flutter's Material widgets until the framework migration is planned.
// ignore_for_file: deprecated_member_use, prefer_interpolation_to_compose_strings
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'assessment_session_store.dart';
import 'assessment_catalog.dart';
import 'assessment_progress_service.dart';
import 'assessment_exploratory_bank.dart';
import 'assessment_bank.dart';

const MethodChannel _assessmentAudioChannel = MethodChannel('ir.ahura.app/assessment_audio');

const _ink = Color(0xFF173B4B), _deep = Color(0xFF174E59), _teal = Color(0xFF55B7A9), _mint = Color(0xFFE5F4F0), _paper = Color(0xFFF7F9F8), _muted = Color(0xFF82949A), _line = Color(0xFFE8EEEC);

class _Band {
  const _Band(this.min, this.max, this.title, this.note);
  final int min, max;
  final String title, note;
}
class _Scale {
  const _Scale(this.id, this.title, this.items, this.bands, {this.safety = false, this.allowSkip = false, this.choices = _choices, this.intro, this.reverseScoredItemIndexes = const <int>{}, this.contextGate});
  final String id;
  final String title;
  final List<String> items;
  final List<_Band> bands;
  final bool safety;
  final bool allowSkip;
  final List<String> choices;
  final String? intro;
  final Set<int> reverseScoredItemIndexes;
  final String? contextGate;
}
const _choices = ['اصلاً', 'چند روز', 'بیش از نیمی از روزها', 'تقریباً هر روز'];
const _scales = <_Scale>[
  _Scale('gad7', 'ارزیابی اضطراب (GAD-7)', [
    'احساس عصبی بودن، اضطراب یا بی‌قراری داشته‌اید؟',
    'نتوانسته‌اید نگرانی خود را متوقف کنید یا آن را کنترل کنید؟',
    'دربارهٔ موضوعات مختلف بیش از اندازه نگران بوده‌اید؟',
    'آرام و ریلکس شدن برایتان دشوار بوده است؟',
    'آن‌قدر بی‌قرار بوده‌اید که نشستن در یک جا برایتان سخت باشد؟',
    'زود از کوره در رفته‌اید یا تحریک‌پذیر شده‌اید؟',
    'احساس ترس داشته‌اید؛ طوری که انگار اتفاق وحشتناکی ممکن است رخ دهد؟',
  ], [
    _Band(0,4,'حداقل نشانه‌ها','در پاسخ‌ها نشانه‌های اضطراب در سطح پایینی گزارش شده است.'),
    _Band(5,9,'نشانه‌های خفیف','برخی نشانه‌های اضطراب گزارش شده‌اند. توجه به عوامل فشارزا و پیگیری حال خود می‌تواند مفید باشد.'),
    _Band(10,14,'نشانه‌های متوسط','میزان نشانه‌های گزارش‌شده قابل توجه است؛ گفت‌وگو با روان‌شناس می‌تواند به روشن‌تر شدن شرایط کمک کند.'),
    _Band(15,21,'نشانه‌های شدید','نشانه‌های زیادی گزارش شده‌اند. برای ارزیابی دقیق‌تر با متخصص سلامت روان صحبت کنید.'),
  ]),
  _Scale('phq9', 'ارزیابی خلق (PHQ-9)', [
    'علاقه یا لذت کمی به انجام کارها داشته‌اید؟',
    'احساس ناراحتی، افسردگی یا ناامیدی داشته‌اید؟',
    'در به خواب رفتن یا خواب ماندن مشکل داشته‌اید، یا بیش از حد خوابیده‌اید؟',
    'احساس خستگی یا کمبود انرژی داشته‌اید؟',
    'اشتهایتان کم شده یا بیش از حد غذا خورده‌اید؟',
    'احساس بدی نسبت به خود داشته‌اید؛ یا فکر کرده‌اید فردی شکست‌خورده هستید یا خودتان یا خانواده‌تان را ناامید کرده‌اید؟',
    'در تمرکز کردن روی کارهایی مثل خواندن یا تماشای تلویزیون مشکل داشته‌اید؟',
    'آن‌قدر آهسته حرکت یا صحبت کرده‌اید که دیگران متوجه شوند؟ یا برعکس، آن‌قدر بی‌قرار بوده‌اید که بیش از معمول حرکت کنید؟',
    'فکر کرده‌اید بهتر بود مرده بودید یا به نوعی به خودتان آسیب می‌زدید؟',
  ], [
    _Band(0,4,'حداقل نشانه‌ها','پاسخ‌ها نشانه‌های اندکی از مشکلات خلقی را نشان می‌دهند. اگر همچنان نگرانی دارید، احساس خود را نادیده نگیرید.'),
    _Band(5,9,'نشانه‌های خفیف','برخی نشانه‌های خلقی گزارش شده‌اند. بررسی شرایط زندگی و پیگیری تغییرات حالتان می‌تواند مفید باشد.'),
    _Band(10,14,'نشانه‌های متوسط','نشانه‌های گزارش‌شده قابل توجه‌اند؛ ارزیابی و گفت‌وگو با متخصص سلامت روان توصیه می‌شود.'),
    _Band(15,19,'نشانه‌های نسبتاً شدید','نشانه‌های متعددی گزارش شده‌اند. بهتر است برای ارزیابی دقیق‌تر و دریافت حمایت با متخصص صحبت کنید.'),
    _Band(20,27,'نشانه‌های شدید','میزان نشانه‌های گزارش‌شده بالاست. دریافت کمک تخصصی در اولین فرصت اهمیت دارد.'),
  ], safety: true),
];

final _exploratoryScales = allAhuraExploratoryAssessments.map((assessment) {
  final maximum = assessment.maximumScore;
  return _Scale(
    assessment.id,
    assessment.title,
    assessment.items,
    [
      _Band(
        0,
        maximum,
        'مرور پاسخ‌ها',
        'این پرسش‌ها اکتشافی و اختصاصی اهورا هستند. امتیاز، سطح شدت یا تشخیص بالینی محسوب نمی‌شود. پاسخ‌ها فقط برای گفت‌وگوی دقیق‌تر درباره تجربه‌های اخیر شما به کار می‌روند.',
      ),
    ],
    choices: exploratoryResponseLabels,
    allowSkip: true,
    intro: assessment.intro,
    reverseScoredItemIndexes: assessment.reverseScoredItemIndexes,
    contextGate: assessment.contextGate,
  );
}).toList(growable: false);

class AssessmentProgressOverview extends StatefulWidget {
  const AssessmentProgressOverview({super.key});

  @override
  State<AssessmentProgressOverview> createState() =>
      _AssessmentProgressOverviewState();
}

class _AssessmentProgressOverviewState
    extends State<AssessmentProgressOverview> {
  late final AssessmentProgressService _service;
  late final AssessmentSessionStore _store;
  late Future<List<AssessmentProgressSnapshot>> _progressFuture;

  @override
  void initState() {
    super.initState();
    _store = AssessmentSessionStore(storage: FlutterSecureKeyValueStore());
    _service = AssessmentProgressService(store: _store);
    _progressFuture = _service.load();
  }

  Future<void> _openCategoryReport(AssessmentCategoryDefinition category) async {
    try {
      final sessions = await _store.loadAll();
      final entries = <_AssessmentReportEntry>[];
      for (final definition in category.assessments) {
        final bank = allAhuraExploratoryAssessments
            .firstWhere((item) => item.id == definition.id);
        final matching = sessions
            .where((session) => session.assessmentId == definition.id)
            .toList()
          ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
        final answeredCount = matching.isEmpty
            ? 0
            : matching.first.answers.whereType<int>().length;
        if (matching.isEmpty || !matching.first.isCompleted ||
            matching.first.answers.length != bank.items.length ||
            answeredCount < (bank.items.length * 0.8).ceil()) {
          throw StateError('A required assessment is incomplete.');
        }
        final responses = matching.first.answers;
        final score = responses.asMap().entries.fold<int>(0, (sum, entry) {
          final response = entry.value;
          if (response == null) return sum;
          return sum + (bank.reverseScoredItemIndexes.contains(entry.key) ? 4 - response : response);
        });
        final highlights = <_AssessmentHighlight>[];
        final strengths = <_AssessmentHighlight>[];
        for (var index = 0; index < responses.length; index++) {
          final response = responses[index];
          if (response == null) continue;
          final adjusted = bank.reverseScoredItemIndexes.contains(index)
              ? 4 - response
              : response;
          if (adjusted > 0) {
            highlights.add(_AssessmentHighlight(
              question: bank.items[index],
              responseLevel: exploratoryResponseLabels[adjusted],
              score: adjusted,
            ));
          }
          if (bank.reverseScoredItemIndexes.contains(index) && response >= 3) {
            strengths.add(_AssessmentHighlight(
              question: bank.items[index],
              responseLevel: exploratoryResponseLabels[response],
              score: response,
            ));
          }
        }
        highlights.sort((a, b) => b.score.compareTo(a.score));
        entries.add(_AssessmentReportEntry(
          title: bank.title,
          score: score,
          maximum: answeredCount * 4,
          answeredCount: answeredCount,
          totalCount: bank.items.length,
          highlights: highlights.take(3).toList(growable: false),
          strengths: strengths.take(2).toList(growable: false),
        ));
      }
      if (!mounted) return;
      Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => _CategoryReportPage(
          title: category.title,
          entries: entries,
        ),
      ));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('گزارش آماده نشد؛ ابتدا هر سه ارزیابی را کامل کن.')),
      );
    }
  }

  Future<void> _confirmClear() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('پاک‌کردن سوابق آزمون‌ها'),
        content: const Text(
          'تمام پاسخ‌ها و پیشرفت آزمون‌های ذخیره‌شده روی این دستگاه حذف می‌شوند. این کار قابل بازگشت نیست.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('انصراف'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('پاک‌کردن'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await _service.deleteAllSessions();
      if (!mounted) return;
      setState(() => _progressFuture = _service.load());
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('سوابق آزمون‌ها از این دستگاه پاک شد.')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('پاک‌کردن سوابق انجام نشد؛ دوباره تلاش کنید.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        FutureBuilder<List<AssessmentProgressSnapshot>>(
          future: _progressFuture,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Text(
                'وضعیت پیشرفت فعلاً در دسترس نیست.',
                style: TextStyle(fontSize: 10, color: _muted),
              );
            }
            if (!snapshot.hasData) {
              return Container(
                height: 3,
                decoration: BoxDecoration(
                  color: _line,
                  borderRadius: BorderRadius.circular(8),
                ),
              );
            }
            return Column(
              children: [
                for (final item in snapshot.data!) ...[
                  Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(color: _line),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.category.title,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: _ink,
                            ),
                          ),
                        ),
                        Text(
                          '${item.progress.completedCount} از ۳ تکمیل',
                          style: const TextStyle(fontSize: 9, color: _muted),
                        ),
                        const SizedBox(width: 8),
                        if (item.reportAvailable)
                          IconButton(
                            tooltip: 'مشاهده گزارش حوزه',
                            onPressed: () => _openCategoryReport(item.category),
                            icon: const Icon(Icons.article_outlined, size: 18),
                            color: _deep,
                            visualDensity: VisualDensity.compact,
                          )
                        else
                          const Icon(
                            Icons.lock_outline_rounded,
                            size: 15,
                            color: _muted,
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            );
          },
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: _confirmClear,
            icon: const Icon(Icons.delete_outline_rounded, size: 16),
            label: const Text('پاک‌کردن سوابق آزمون‌ها'),
            style: TextButton.styleFrom(
              foregroundColor: _muted,
              textStyle: const TextStyle(fontSize: 9),
            ),
          ),
        ),
      ],
    );
  }
}

class AssessmentsPage extends StatelessWidget {
  const AssessmentsPage({super.key});

  IconData _iconFor(String key) {
    switch (key) {
      case 'waves': return Icons.waves_rounded;
      case 'cloud': return Icons.cloud_outlined;
      case 'leaf': return Icons.spa_rounded;
      case 'heart': return Icons.favorite_outline_rounded;
      case 'user': return Icons.person_outline_rounded;
      case 'sun': return Icons.wb_sunny_outlined;
      case 'moon': return Icons.nights_stay_outlined;
      case 'brain': return Icons.psychology_alt_rounded;
      case 'shield': return Icons.shield_outlined;
      case 'flower': return Icons.local_florist_outlined;
      case 'balance': return Icons.balance_rounded;
      default: return Icons.spa_outlined;
    }
  }

  Future<void> _openScale(BuildContext context, _Scale? scale) async {
    if (scale == null) return;
    if (scale.contextGate != null) {
      final accepted = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('بررسی تناسب ارزیابی'),
          content: Text('${scale.contextGate} آیا این شرایط درباره تو صدق می‌کند؟'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('خیر')),
            FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('بله')),
          ],
        ),
      );
      if (accepted != true || !context.mounted) return;
    }
    if (!context.mounted) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => _ScaleFlow(scale: scale)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scalesById = {for (final scale in _exploratoryScales) scale.id: scale};
    final categories = completeAssessmentCatalog;
    return ListView(
      padding: const EdgeInsets.fromLTRB(17, 12, 17, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(19),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [Color(0xFF102F43), Color(0xFF155D68), Color(0xFF287C79)],
            ),
            borderRadius: BorderRadius.circular(25),
            boxShadow: const [
              BoxShadow(color: Color(0x24102F43), blurRadius: 22, offset: Offset(0, 10)),
            ],
          ),
          child: Row(children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(.13),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white.withOpacity(.18)),
              ),
              child: const Icon(Icons.psychology_alt_rounded, color: Colors.white, size: 29),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Text(
                'آزمون‌های اهورا',
                style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900),
              ),
            ),
            const Icon(Icons.auto_awesome_rounded, color: Color(0xFFBDE8DF), size: 23),
          ]),
        ),
        const SizedBox(height: 20),
        Row(children: [
          const Expanded(
            child: Text('حوزه‌های ارزیابی', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: _ink)),
          ),
          Text('${categories.length} حوزه', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: _muted)),
        ]),
        const SizedBox(height: 10),
        for (var categoryIndex = 0; categoryIndex < categories.length; categoryIndex++)
          Container(
            margin: const EdgeInsets.only(bottom: 9),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(19),
              border: Border.all(color: _line),
              boxShadow: const [
                BoxShadow(color: Color(0x07173B4B), blurRadius: 13, offset: Offset(0, 4)),
              ],
            ),
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(19),
              clipBehavior: Clip.antiAlias,
              child: Theme(
                data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                tilePadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 3),
                childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                leading: Container(
                  width: 39,
                  height: 39,
                  decoration: BoxDecoration(
                    color: [
                      const Color(0xFFE6F2F0),
                      const Color(0xFFECEBFA),
                      const Color(0xFFF9EDE7),
                      const Color(0xFFEAF1E9),
                    ][categoryIndex % 4],
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(
                    _iconFor(categories[categoryIndex].iconKey),
                    color: [
                      const Color(0xFF397E86),
                      const Color(0xFF6975B8),
                      const Color(0xFFB77C68),
                      const Color(0xFF648D78),
                    ][categoryIndex % 4],
                    size: 21,
                  ),
                ),
                title: Text(
                  categories[categoryIndex].title,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: _ink),
                ),
                trailing: const Icon(Icons.keyboard_arrow_down_rounded, color: _muted, size: 23),
                children: [
                  for (final definition in categories[categoryIndex].assessments)
                    Builder(builder: (context) {
                      final scale = scalesById[definition.id];
                      return Container(
                        margin: const EdgeInsets.only(top: 5),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF7FAF9),
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(color: _line),
                        ),
                        child: Material(
                          color: const Color(0xFFF7FAF9),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                            side: const BorderSide(color: _line),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: ListTile(
                            dense: true,
                          visualDensity: const VisualDensity(vertical: -1),
                          title: Text(
                            definition.title,
                            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: _ink),
                          ),
                          trailing: Icon(
                            scale == null ? Icons.lock_clock_rounded : Icons.arrow_back_ios_new_rounded,
                            color: scale == null ? _muted : _deep,
                            size: 14,
                          ),
                            onTap: scale == null ? null : () => _openScale(context, scale),
                          ),
                        ),
                      );
                    }),
                ],
                ),
              ),
            ),
          ),
        const SizedBox(height: 15),
        const Text('غربالگری‌های استاندارد', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: _ink)),
        const SizedBox(height: 8),
        for (final scale in _scales)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _line),
            ),
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: _mint,
                  child: Icon(scale.safety ? Icons.favorite_outline_rounded : Icons.spa_outlined, color: _deep),
                ),
                title: Text(scale.title, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: _ink)),
                trailing: const Icon(Icons.arrow_back_ios_new_rounded, size: 13, color: _muted),
                onTap: () => _openScale(context, scale),
              ),
            ),
          ),
      ],
    );
  }
}

class _AssessmentHighlight {
  const _AssessmentHighlight({
    required this.question,
    required this.responseLevel,
    required this.score,
  });
  final String question;
  final String responseLevel;
  final int score;
}

class _AssessmentReportEntry {
  const _AssessmentReportEntry({
    required this.title,
    required this.score,
    required this.maximum,
    required this.answeredCount,
    required this.totalCount,
    required this.highlights,
    required this.strengths,
  });
  final String title;
  final int score;
  final int maximum;
  final int answeredCount;
  final int totalCount;
  final List<_AssessmentHighlight> highlights;
  final List<_AssessmentHighlight> strengths;
}

class _CategoryReportPage extends StatelessWidget {
  const _CategoryReportPage({
    required this.title,
    required this.entries,
  });
  final String title;
  final List<_AssessmentReportEntry> entries;

  String get _guidance {
    switch (title) {
      case 'اضطراب و ترس':
        return 'اگر نگرانی یا ترس باعث می‌شود از موقعیت‌ها فاصله بگیری یا تمرکزت به‌هم بریزد، ثبت موقعیت‌های محرک و بررسی راه‌های مواجهه تدریجی می‌تواند نقطه شروع باشد. اگر این وضعیت در زندگی روزمره اختلال ایجاد می‌کند، گفت‌وگو با روان‌شناس کمک‌کننده است.';
      case 'افسردگی و خلق':
        return 'اگر افت خلق یا کاهش علاقه ادامه‌دار شده، به تغییرات خواب، انرژی و ارتباط‌ها هم توجه کن. شروع فعالیت‌های کوچک و قابل انجام می‌تواند کمک‌کننده باشد؛ در صورت تداوم یا اختلال در عملکرد، ارزیابی تخصصی را در اولویت بگذار.';
      case 'استرس و فرسودگی':
        return 'فشارها را به بخش‌های قابل تغییر و خارج از کنترل تقسیم کن. استراحت واقعی، مرزبندی در کار یا تحصیل و درخواست حمایت می‌تواند به بازیابی کمک کند. اگر خستگی پایدار است، بررسی تخصصی لازم است.';
      case 'روابط عاطفی و بین‌فردی':
        return 'به موقعیت‌هایی توجه کن که در آن‌ها بیان نیاز، اعتماد یا حفظ مرزها دشوار می‌شود. گفت‌وگوی روشن، شنیدن فعال و درخواست مشخص می‌تواند کیفیت ارتباط را بهتر کند؛ در روابط ناامن، اولویت با امنیت و حمایت مناسب است.';
      case 'عزت‌نفس و خودشناسی':
        return 'ارزش خودت را فقط با عملکرد، ظاهر یا تأیید دیگران نسنج. ثبت توانمندی‌ها، شناخت ارزش‌های شخصی و تمرین گفت‌وگوی منصفانه با خود می‌تواند به ساختن نگاه متعادل‌تر کمک کند.';
      case 'تنظیم هیجان':
        return 'پیش از واکنش، مکث کوتاهی ایجاد کن و نام هیجانی را که تجربه می‌کنی مشخص کن. شناخت محرک‌ها و انتخاب راه بیان امن و متناسب، به‌تدریج دامنه انتخاب‌هایت را بیشتر می‌کند.';
      case 'خواب و انرژی':
        return 'زمان خواب و بیداری، مصرف کافئین، نور صفحه و تغییرات انرژی روزانه را چند روز ثبت کن. اگر مشکل خواب مداوم است یا با خستگی شدید روزانه همراه می‌شود، ارزیابی پزشک یا متخصص خواب مناسب است.';
      case 'تمرکز و عملکرد شناختی':
        return 'کارها را به گام‌های کوتاه تقسیم کن، عوامل حواس‌پرتی را کاهش بده و کارهای نیازمند تمرکز را در زمان مناسب انرژی قرار بده. دشواری پایدار یا تازه‌شروع‌شده در حافظه و تمرکز، به‌ویژه اگر بر عملکرد اثر گذاشته، نیازمند بررسی حرفه‌ای است.';
      case 'تجربه‌های دشوار و تروما':
        return 'لازم نیست برای فهمیدن وضعیتت جزئیات تجربه دشوار را بازگو کنی. توجه به احساس امنیت امروز، مرزهای شخصی و منابع حمایتی کافی است. اگر خاطره‌ها یا واکنش‌ها آزاردهنده‌اند، کمک گرفتن از درمانگر آشنا با رویکرد حساس به تروما می‌تواند مفید باشد.';
      case 'سوگ و تغییرات زندگی':
        return 'سوگ و سازگاری با تغییر زمان‌بندی یکسانی ندارند. به نیازهای روزمره، حمایت اطرافیان و راه‌هایی که به حفظ معنا کمک می‌کنند توجه کن. اگر رنج طولانی یا مختل‌کننده شده، گفت‌وگو با متخصص می‌تواند کمک‌کننده باشد.';
      case 'تصویر بدنی و رفتارهای خوردن':
        return 'به‌جای قضاوت درباره بدن یا غذا، به احساس‌ها و موقعیت‌هایی توجه کن که بر رابطه‌ات با خوردن اثر می‌گذارند. اگر محدودیت شدید غذا، پرخوری همراه با رنج، رفتارهای جبرانی یا نگرانی جدی درباره بدن وجود دارد، از متخصص واجد صلاحیت کمک بگیر.';
      default:
        return 'منابع حمایتی، ارزش‌های شخصی و تجربه‌های موفق گذشته را شناسایی کن. تاب‌آوری به معنی تحمل بی‌وقفه فشار نیست؛ استفاده از کمک، استراحت و تغییر مسیر هم بخشی از سازگاری سالم است.';
    }
  }

  String get _patternSummary {
    if (entries.isEmpty) return 'برای تهیه جمع‌بندی، داده کافی در دسترس نیست.';
    final ordered = [...entries]..sort((a, b) =>
        (b.score / b.maximum).compareTo(a.score / a.maximum));
    final high = ordered.first;
    final low = ordered.last;
    final gap = (high.score / high.maximum) - (low.score / low.maximum);
    if (gap < 0.10) {
      return 'در این نوبت پاسخ‌دهی، سه زیرحوزه به هم نزدیک‌اند و یک محور به‌وضوح غالب نیست. این الگو فقط توصیف پاسخ‌های فعلی توست و به‌تنهایی درباره شدت یا علت دشواری‌ها چیزی ثابت نمی‌کند.';
    }
    return 'در پاسخ‌های این نوبت، موضوع «${high.title}» نسبت به دو محور دیگر بیشتر برجسته شده است. این تفاوت می‌تواند سرنخی برای گفت‌وگوی دقیق‌تر درباره تجربه‌های اخیرت باشد؛ نه نشانه تشخیص یا شدت یک مشکل. موضوع «${low.title}» در مقایسه با دو محور دیگر کمتر گزارش شده است.';
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _paper,
    appBar: AppBar(
      title: Text('گزارش حوزه $title', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
      backgroundColor: _paper,
    ),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(color: _mint, borderRadius: BorderRadius.circular(18)),
          child: const Text(
            'این گزارش خلاصه پاسخ‌های ثبت‌شده در سه ارزیابی است. امتیازها توصیفی‌اند و با هنجار جمعیت، آستانه تشخیصی یا شدت اختلال مقایسه نمی‌شوند.',
            style: TextStyle(fontSize: 10, height: 1.9, color: _deep),
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: _line)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('جمع‌بندی پاسخ‌های تو', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: _deep)),
            const SizedBox(height: 7),
            Text(_patternSummary, style: const TextStyle(fontSize: 11, height: 1.9, color: _ink)),
          ]),
        ),
        const SizedBox(height: 12),
        for (final entry in entries) ...[
          Container(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: _line)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(entry.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: _ink)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text('شاخص توصیفی پاسخ‌ها: ${entry.score} از ${entry.maximum}', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: _deep)),
                    const SizedBox(width: 8),
                    Text('${entry.answeredCount} از ${entry.totalCount} پاسخ', style: const TextStyle(fontSize: 9, color: _muted)),
                  ],
                ),
                const SizedBox(height: 10),
                const Text('پاسخ‌هایی که بیشتر برجسته شده‌اند', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: _muted)),
                const SizedBox(height: 7),
                if (entry.highlights.isEmpty)
                  const Text('در این ارزیابی، پاسخ با فراوانی بالاتر ثبت نشده است.', style: TextStyle(fontSize: 10, color: _muted))
                else
                  for (final highlight in entry.highlights)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 7),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('• ', style: TextStyle(color: _teal)),
                          Expanded(child: Text('${highlight.question}  (${highlight.responseLevel})', style: const TextStyle(fontSize: 10, height: 1.7, color: _ink))),
                        ],
                      ),
                    ),
                if (entry.strengths.isNotEmpty) ...[
                  const SizedBox(height: 7),
                  const Text('منابع و توانمندی‌های دیده‌شده در پاسخ‌ها', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: _deep)),
                  const SizedBox(height: 6),
                  for (final strength in entry.strengths)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Icon(Icons.check_circle_outline_rounded, color: _teal, size: 14),
                        const SizedBox(width: 6),
                        Expanded(child: Text('${strength.question}  (${strength.responseLevel})', style: const TextStyle(fontSize: 9, height: 1.7, color: _ink))),
                      ]),
                    ),
                ],
              ],
            ),
          ),
        ],
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('پیشنهاد برای قدم بعدی', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: _deep)),
              const SizedBox(height: 7),
              Text(_guidance, style: const TextStyle(fontSize: 11, height: 1.9, color: _ink)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'این گزارش ابزار تشخیصی نیست و جایگزین مصاحبه یا ارزیابی تخصصی نمی‌شود. پرسش‌نامه‌های اختصاصی اهورا پیش از استفاده بالینی نیازمند بررسی روان‌سنجی هستند.',
          style: TextStyle(fontSize: 9, height: 1.8, color: _muted),
        ),
      ],
    ),
  );
}

class _ScaleFlow extends StatefulWidget {
  const _ScaleFlow({required this.scale});
  final _Scale scale;
  @override
  State<_ScaleFlow> createState()=>_ScaleFlowState();
}
class _ScaleFlowState extends State<_ScaleFlow> with WidgetsBindingObserver {
  late final List<int?> answers=List<int?>.filled(widget.scale.items.length,null);
  final _sessionStore = AssessmentSessionStore(storage: FlutterSecureKeyValueStore());
  late DateTime _startedAt;
  bool _restoreFinished = false;
  bool _hasInteracted = false;
  bool _saveWarningShown = false;
  Future<void> _saveQueue = Future<void>.value();
  int index=0;
  bool finished=false;
  Timer? _advanceTimer;
  bool _isAdvancing = false;
  bool _audioEnabled = false;
  double _audioVolume = 0.12;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startedAt = DateTime.now();
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    try {
      final saved = await _sessionStore.load(widget.scale.id).timeout(const Duration(seconds: 2), onTimeout: () => null);
      if (!mounted) return;
      if (!_hasInteracted && saved != null && saved.answers.length == answers.length) {
        for (var i = 0; i < answers.length; i++) {
          answers[i] = saved.answers[i];
        }
        _startedAt = saved.startedAt;
        final next = answers.indexWhere((answer) => answer == null);
        index = next < 0 ? answers.length - 1 : next;
        finished = saved.isCompleted;
      } else if (saved != null && saved.answers.length != answers.length) {
        // The assessment was expanded in a new content version. Old partial
        // answers cannot be mapped safely to the revised item order.
        await _sessionStore.delete(widget.scale.id);
      }
    } catch (_) {
      // Keep the current session usable if secure storage is unavailable.
    }
    _restoreFinished = true;
    if (mounted) setState(() {});
    if (_hasInteracted) _saveSession(complete: finished);
    if (!finished) unawaited(_startAmbientAudio());
  }

  Future<void> _saveSession({bool complete = false}) {
    if (!_restoreFinished) return Future<void>.value();
    final now = DateTime.now();
    final snapshot = AssessmentSession(
      assessmentId: widget.scale.id,
      startedAt: _startedAt,
      updatedAt: now,
      completedAt: complete ? now : null,
      answers: List<int?>.of(answers),
    );
    // Serialize writes so a slower earlier request can never overwrite a newer answer.
    final operation = _saveQueue.then((_) => _sessionStore.save(snapshot));
    _saveQueue = operation.catchError((_) {
      if (mounted && !_saveWarningShown) {
        _saveWarningShown = true;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('ذخیره امن پاسخ‌ها انجام نشد؛ لطفاً فضای ذخیره‌سازی دستگاه را بررسی کنید.')),
        );
      }
    });
    return _saveQueue;
  }
  int get answeredCount => answers.whereType<int>().length;
  int get maximumScore => answeredCount * (widget.scale.choices.length - 1);
  int get score => answers.asMap().entries.fold<int>(
    0,
    (sum, entry) => sum + (entry.value == null
        ? 0
        : widget.scale.reverseScoredItemIndexes.contains(entry.key)
            ? (widget.scale.choices.length - 1) - entry.value!
            : entry.value!),
  );
  _Band get band {
    if (widget.scale.allowSkip && answeredCount < widget.scale.items.length) {
      return _Band(0, maximumScore, 'مرور پاسخ‌های ثبت‌شده',
        'از ${widget.scale.items.length} سؤال، به ${answeredCount} سؤال پاسخ داده‌ای. این امتیاز فقط بر پایه پاسخ‌های ثبت‌شده است و به دلیل وجود پاسخ‌های خالی با تکمیل کامل قابل مقایسه نیست.');
    }
    return widget.scale.bands.firstWhere((b) => score >= b.min && score <= b.max);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _advanceTimer?.cancel();
    unawaited(_assessmentAudioChannel.invokeMethod<void>('stop').catchError((_) {}));
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && _audioEnabled) {
      unawaited(_stopAmbientAudio());
    }
  }

  Future<void> _startAmbientAudio({bool showError = false}) async {
    if (_audioEnabled || finished) return;
    try {
      await _assessmentAudioChannel.invokeMethod<void>('start', {'volume': _audioVolume});
      if (!mounted) {
        await _assessmentAudioChannel.invokeMethod<void>('stop');
        return;
      }
      setState(() => _audioEnabled = true);
    } catch (_) {
      if (!mounted || !showError) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('پخش صدای زمینه در این دستگاه در دسترس نیست.')),
      );
    }
  }

  Future<void> _toggleAmbientAudio() async {
    if (_audioEnabled) {
      await _stopAmbientAudio();
      return;
    }
    await _startAmbientAudio(showError: true);
  }

  Future<void> _stopAmbientAudio() async {
    try {
      await _assessmentAudioChannel.invokeMethod<void>('stop');
    } catch (_) {
      // Audio is optional; the assessment remains usable if the audio channel fails.
    }
    if (mounted && _audioEnabled) setState(() => _audioEnabled = false);
  }

  Future<void> _setAmbientVolume(double value) async {
    _audioVolume = value;
    if (_audioEnabled) {
      try {
        await _assessmentAudioChannel.invokeMethod<void>('setVolume', {'volume': value});
      } catch (_) {
        if (mounted) setState(() => _audioEnabled = false);
      }
    }
  }

  Future<void> _showAudioControls() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('صدای زمینه آرام', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: _deep)),
            const SizedBox(height: 7),
            const Text('این صدای اختصاصی و ملایم کاملاً اختیاری است و در نمره آزمون نقشی ندارد.',
              textAlign: TextAlign.center, style: TextStyle(fontSize: 10, height: 1.8, color: _muted)),
            const SizedBox(height: 14),
            Row(children: [
              const Icon(Icons.volume_down_rounded, color: _muted),
              Expanded(child: Slider(
                value: _audioVolume,
                min: 0.02,
                max: 0.22,
                divisions: 10,
                activeColor: _teal,
                onChanged: (value) {
                  setSheetState(() => _audioVolume = value);
                  setState(() => _audioVolume = value);
                  unawaited(_setAmbientVolume(value));
                },
              )),
              const Icon(Icons.volume_up_rounded, color: _muted),
            ]),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: () {
                Navigator.pop(sheetContext);
                unawaited(_toggleAmbientAudio());
              },
              style: FilledButton.styleFrom(backgroundColor: _deep, foregroundColor: Colors.white),
              icon: Icon(_audioEnabled ? Icons.volume_off_rounded : Icons.graphic_eq_rounded),
              label: Text(_audioEnabled ? 'خاموش‌کردن صدا' : 'پخش صدای آرام'),
            ),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context)=>Scaffold(
    backgroundColor:_paper,
    appBar: AppBar(
      title: Text(widget.scale.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
      backgroundColor: _paper,
      actions: finished ? const [] : [
        IconButton(
          tooltip: _audioEnabled ? 'خاموش‌کردن صدای آرام' : 'پخش صدای آرام',
          onPressed: _toggleAmbientAudio,
          icon: Icon(_audioEnabled ? Icons.graphic_eq_rounded : Icons.volume_off_rounded, color: _audioEnabled ? _teal : _muted),
        ),
        IconButton(tooltip: 'تنظیم صدای زمینه', onPressed: _showAudioControls, icon: const Icon(Icons.tune_rounded, color: _muted)),
      ],
    ),
    body:finished?_result():_question(),
  );

  void _completeOrAdvance(int answeredIndex) {
    if (!mounted || index != answeredIndex) return;
    if (answeredIndex < widget.scale.items.length - 1) {
      setState(() {
        index = answeredIndex + 1;
        _isAdvancing = false;
      });
      return;
    }
    _hasInteracted = true;
    setState(() {
      finished = true;
      _isAdvancing = false;
    });
    _saveSession(complete: true);
    unawaited(_stopAmbientAudio());
    if (widget.scale.safety && (answers.last ?? 0) > 0) {
      _showSafety();
    }
  }

  void _selectAnswer(int? option) {
    if (_isAdvancing) return;
    final answeredIndex = index;
    _advanceTimer?.cancel();
    _hasInteracted = true;
    setState(() {
      answers[answeredIndex] = option;
      _isAdvancing = true;
    });
    _saveSession();
    _advanceTimer = Timer(const Duration(milliseconds: 260), () {
      _completeOrAdvance(answeredIndex);
    });
  }

  Widget _question() {
    return SafeArea(
      top: false,
      child: LayoutBuilder(builder: (context, constraints) {
        final compact = constraints.maxHeight < 650;
        final progress = (index + 1) / widget.scale.items.length;
        final horizontal = compact ? 13.0 : 19.0;
        return Padding(
          padding: EdgeInsets.fromLTRB(horizontal, 7, horizontal, 8),
          child: Column(children: [
            Container(
              padding: EdgeInsets.fromLTRB(15, compact ? 11 : 14, 15, compact ? 11 : 14),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [_deep, Color(0xFF287C79)],
                ),
                borderRadius: BorderRadius.circular(19),
                boxShadow: const [
                  BoxShadow(color: Color(0x1C174E59), blurRadius: 15, offset: Offset(0, 6)),
                ],
              ),
              child: Column(children: [
                Row(children: [
                  Container(
                    width: 34,
                    height: 34,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: Colors.white.withOpacity(.15), borderRadius: BorderRadius.circular(11)),
                    child: Text(
                      '${(index + 1).toString().padLeft(2, '0')}',
                      style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w900),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('مسیر پاسخ‌گویی', style: TextStyle(color: Color(0xFFD8EEE9), fontSize: 9)),
                    Text(
                      'پرسش ${index + 1} از ${widget.scale.items.length}',
                      style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w900),
                    ),
                  ])),
                  Text('${(progress * 100).round()}٪', style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w900)),
                ]),
                const SizedBox(height: 11),
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    backgroundColor: Colors.white.withOpacity(.18),
                    color: const Color(0xFF9FE0D2),
                  ),
                ),
              ]),
            ),
            SizedBox(height: compact ? 9 : 13),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                widget.scale.intro ?? 'در دو هفتهٔ گذشته',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 10, color: _muted, fontWeight: FontWeight.w600),
              ),
            ),
            SizedBox(height: compact ? 7 : 11),
            Expanded(
              flex: 5,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                child: Container(
                  key: ValueKey(index),
                  width: double.infinity,
                  padding: EdgeInsets.all(compact ? 15 : 21),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      colors: [Colors.white, Color(0xFFF0F7F5)],
                    ),
                    borderRadius: BorderRadius.circular(23),
                    border: Border.all(color: const Color(0xFFDCEAE6)),
                    boxShadow: const [
                      BoxShadow(color: Color(0x0C173B4B), blurRadius: 20, offset: Offset(0, 7)),
                    ],
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Container(
                        width: 31,
                        height: 4,
                        decoration: BoxDecoration(color: _teal, borderRadius: BorderRadius.circular(9)),
                      ),
                      const Spacer(),
                      const Icon(Icons.auto_awesome_rounded, color: Color(0xFF7DAFA5), size: 18),
                    ]),
                    const Spacer(),
                    Expanded(
                      flex: 5,
                      child: Center(
                        child: SingleChildScrollView(
                          child: Text(
                            widget.scale.items[index],
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              fontSize: compact ? 15 : 18,
                              height: 1.8,
                              fontWeight: FontWeight.w900,
                              color: _ink,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const Spacer(),
                    const Text(
                      'کدام گزینه به تجربه تو نزدیک‌تر است؟',
                      style: TextStyle(fontSize: 10, color: _muted, fontWeight: FontWeight.w600),
                    ),
                  ]),
                ),
              ),
            ),
            SizedBox(height: compact ? 8 : 11),
            Expanded(
              flex: 6,
              child: Column(children: [
                for (var option = 0; option < widget.scale.choices.length; option++)
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        bottom: option == widget.scale.choices.length - 1 ? 0 : (compact ? 5 : 7),
                      ),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        decoration: BoxDecoration(
                          color: answers[index] == option ? const Color(0xFFE2F3EE) : Colors.white,
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(
                            color: answers[index] == option ? _teal : _line,
                            width: answers[index] == option ? 1.6 : 1,
                          ),
                          boxShadow: const [
                            BoxShadow(color: Color(0x06173B4B), blurRadius: 8, offset: Offset(0, 3)),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(15),
                          child: InkWell(
                            onTap: _isAdvancing ? null : () => _selectAnswer(option),
                            borderRadius: BorderRadius.circular(15),
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: 13, vertical: compact ? 3 : 6),
                              child: Row(children: [
                                Container(
                                  width: 27,
                                  height: 27,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: answers[index] == option ? _deep : const Color(0xFFF0F4F3),
                                    borderRadius: BorderRadius.circular(9),
                                  ),
                                  child: answers[index] == option
                                      ? const Icon(Icons.check_rounded, color: Colors.white, size: 17)
                                      : Text(
                                          '${option + 1}',
                                          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: _muted),
                                        ),
                                ),
                                const SizedBox(width: 11),
                                Expanded(
                                  child: Text(
                                    widget.scale.choices[option],
                                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: _ink),
                                  ),
                                ),
                                if (answers[index] == option)
                                  const Icon(Icons.check_circle_rounded, color: _teal, size: 18),
                              ]),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ]),
            ),
            SizedBox(height: compact ? 6 : 9),
            Row(children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: index > 0
                      ? OutlinedButton.icon(
                          onPressed: () {
                            _advanceTimer?.cancel();
                            setState(() {
                              index--;
                              _isAdvancing = false;
                            });
                          },
                          icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                          label: const Text('بازگشت'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: _deep,
                            side: const BorderSide(color: _line),
                            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
                          ),
                        )
                      : const Text(
                          'با انتخاب پاسخ، پرسش بعدی نمایش داده می‌شود.',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 9, color: _muted),
                        ),
                ),
              ),
              if (widget.scale.allowSkip)
                TextButton(
                  onPressed: _isAdvancing ? null : () => _selectAnswer(null),
                  style: TextButton.styleFrom(foregroundColor: _muted, padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6)),
                  child: const Text('بدون پاسخ', style: TextStyle(fontSize: 9)),
                ),
              if (_isAdvancing)
                const SizedBox(width: 17, height: 17, child: CircularProgressIndicator(strokeWidth: 2, color: _teal)),
              const SizedBox(width: 7),
              const Text('ذخیره خودکار', style: TextStyle(fontSize: 9, color: _muted)),
            ]),
          ]),
        );
      }),
    );
  }

  Widget _resultPanel({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: _line),
        boxShadow: const [
          BoxShadow(color: Color(0x07173B4B), blurRadius: 13, offset: Offset(0, 4)),
        ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: _deep)),
        const SizedBox(height: 9),
        child,
      ]),
    );
  }

  Widget _result() {
    final safety = widget.scale.safety && (answers.last ?? 0) > 0;
    final exploratory = widget.scale.allowSkip;
    final rankedItems = List<int>.generate(answers.length, (index) => index)
        .where((index) => answers[index] != null)
        .toList()
      ..sort((a, b) => answers[b]!.compareTo(answers[a]!));
    final choiceCounts = List<int>.generate(
      widget.scale.choices.length,
      (option) => answers.where((answer) => answer == option).length,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(17, 16, 17, 30),
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 21),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [_deep, Color(0xFF236F70), Color(0xFF3B8F83)],
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: const [
              BoxShadow(color: Color(0x24174E59), blurRadius: 20, offset: Offset(0, 8)),
            ],
          ),
          child: Column(children: [
            Container(
              width: 47,
              height: 47,
              decoration: BoxDecoration(color: Colors.white.withOpacity(.14), borderRadius: BorderRadius.circular(16)),
              child: const Icon(Icons.insights_rounded, color: Colors.white, size: 26),
            ),
            const SizedBox(height: 10),
            const Text('نتیجهٔ ارزیابی تو', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: Colors.white)),
            const SizedBox(height: 8),
            Text(score.toString(), style: const TextStyle(fontSize: 43, height: 1.1, fontWeight: FontWeight.w900, color: Colors.white)),
            const SizedBox(height: 4),
            Text(
              exploratory ? 'شاخص توصیفی پاسخ‌ها • از $maximumScore' : 'از $maximumScore امتیاز',
              style: const TextStyle(fontSize: 10, color: Color(0xFFDCEEEA)),
            ),
            const SizedBox(height: 13),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
              decoration: BoxDecoration(color: Colors.white.withOpacity(.13), borderRadius: BorderRadius.circular(30)),
              child: Text(
                '$answeredCount از ${widget.scale.items.length} پرسش پاسخ داده شده',
                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.white),
              ),
            ),
          ]),
        ),
        if (answeredCount < widget.scale.items.length) ...[
          const SizedBox(height: 11),
          _resultPanel(
            title: 'پاسخ‌های ثبت‌شده',
            child: Text(
              'به $answeredCount پرسش از ${widget.scale.items.length} پرسش پاسخ داده‌ای. موارد بی‌پاسخ در محاسبه شاخص وارد نشده‌اند؛ بنابراین این گزارش فقط بر پایه پاسخ‌های موجود تنظیم شده است.',
              style: const TextStyle(fontSize: 10, height: 1.9, color: _ink),
            ),
          ),
        ],
        if (exploratory) ...[
          _resultPanel(
            title: 'ترکیب پاسخ‌ها',
            child: Column(children: [
              for (var option = 0; option < widget.scale.choices.length; option++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(children: [
                    Expanded(
                      flex: 4,
                      child: Text(widget.scale.choices[option], style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: _ink)),
                    ),
                    Expanded(
                      flex: 5,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: LinearProgressIndicator(
                          value: answeredCount == 0 ? 0 : choiceCounts[option] / answeredCount,
                          minHeight: 7,
                          backgroundColor: _line,
                          color: _teal,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 24,
                      child: Text(
                        '${choiceCounts[option]}',
                        textAlign: TextAlign.end,
                        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: _deep),
                      ),
                    ),
                  ]),
                ),
            ]),
          ),
          if (rankedItems.isNotEmpty)
            _resultPanel(
              title: 'پاسخ‌های پررنگ‌تر',
              child: Column(children: [
                for (final itemIndex in rankedItems.take(3))
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 9),
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(color: const Color(0xFFF5F9F7), borderRadius: BorderRadius.circular(13)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(
                        widget.scale.items[itemIndex],
                        style: const TextStyle(fontSize: 10, height: 1.8, fontWeight: FontWeight.w700, color: _ink),
                      ),
                      const SizedBox(height: 5),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          widget.scale.choices[answers[itemIndex]!],
                          style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: _deep),
                        ),
                      ),
                    ]),
                  ),
              ]),
            ),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(17),
              border: Border.all(color: _line),
            ),
            child: Theme(
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                tilePadding: const EdgeInsets.symmetric(horizontal: 15),
                title: const Text('مرور همه پاسخ‌ها', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: _deep)),
                children: [
                  for (var itemIndex = 0; itemIndex < answers.length; itemIndex++)
                    ListTile(
                      dense: true,
                      title: Text(
                        '${itemIndex + 1}. ${widget.scale.items[itemIndex]}',
                        style: const TextStyle(fontSize: 9, height: 1.7, color: _ink),
                      ),
                      subtitle: Text(
                        answers[itemIndex] == null ? 'بدون پاسخ' : widget.scale.choices[answers[itemIndex]!],
                        style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: _deep),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          _resultPanel(
            title: 'برای تأمل بیشتر',
            child: const Text(
              'به پاسخ‌هایی که بیشتر با تجربه‌ات هماهنگ بودند فکر کن: این تجربه‌ها معمولاً در چه موقعیت‌هایی پررنگ می‌شوند؟ چه چیزی آن‌ها را تشدید یا آرام‌تر می‌کند؟ چه حمایت یا تغییری می‌تواند در روزهای آینده مفید باشد؟',
              style: TextStyle(fontSize: 10, height: 1.9, color: _ink),
            ),
          ),
          _resultPanel(
            title: 'درباره این گزارش',
            child: Text(band.note, style: const TextStyle(fontSize: 10, height: 1.9, color: _ink)),
          ),
        ] else
          _resultPanel(
            title: band.title,
            child: Text(band.note, style: const TextStyle(fontSize: 11, height: 1.9, color: _ink)),
          ),
        if (safety) ...[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF0EB),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFF2C6B6)),
            ),
            child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('مهم: پاسخ تو نیازمند توجه و حمایت است', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: Color(0xFF8E3827))),
              SizedBox(height: 7),
              Text(
                'این پاسخ به‌تنهایی به معنی قصد یا خطر فوری نیست؛ اما مهم است تنها با این احساس نمانی. اگر همین حالا احتمال می‌دهی به خودت آسیب بزنی یا در خطر فوری هستی، به اورژانس محل زندگی‌ات مراجعه کن یا با خدمات فوریت‌های محلی تماس بگیر و از یک فرد قابل اعتماد بخواه کنارت بماند. برای بررسی این افکار، هرچه زودتر با متخصص سلامت روان صحبت کن.',
                style: TextStyle(fontSize: 11, height: 1.9, color: Color(0xFF71382E)),
              ),
            ]),
          ),
        ],
        const SizedBox(height: 13),
        Text(
          exploratory
              ? 'این گزارش توصیفی و مبتنی بر پاسخ‌های همین نوبت است؛ ابزار تشخیصی یا مقیاس شدت بالینی نیست. پرسش‌نامه‌های اختصاصی اهورا برای استفاده بالینی نیازمند بررسی روان‌سنجی مستقل هستند.'
              : 'این نتیجه تشخیص پزشکی یا روان‌شناختی نیست و به‌تنهایی برای تصمیم‌گیری درمانی کافی نیست. اگر علائم ادامه دارند یا زندگی روزمره‌ات را مختل کرده‌اند، با روان‌شناس یا روان‌پزشک مشورت کن.',
          style: const TextStyle(fontSize: 9, height: 1.9, color: _muted),
        ),
        const SizedBox(height: 18),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          style: FilledButton.styleFrom(
            backgroundColor: _deep,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          child: const Text('بازگشت به آزمون‌ها'),
        ),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: () {
            setState(() {
              answers.fillRange(0, answers.length, null);
              index = 0;
              finished = false;
              _startedAt = DateTime.now();
              _hasInteracted = true;
            });
            _saveSession();
            unawaited(_startAmbientAudio());
          },
          style: OutlinedButton.styleFrom(
            foregroundColor: _deep,
            side: const BorderSide(color: _line),
            padding: const EdgeInsets.symmetric(vertical: 13),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          child: const Text('انجام دوباره آزمون'),
        ),
      ],
    );
  }

  Future<void> _showSafety() async {
    if (!mounted) return;
    final urgent = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('می‌خواهیم مطمئن شویم تنها نمانده‌ای'),
        content: const Text(
          'آیا همین حالا احساس می‌کنی ممکن است به خودت آسیب بزنی، یا نمی‌توانی ایمنی خودت را حفظ کنی؟ اگر مطمئن نیستی، گزینه «مطمئن نیستم» را انتخاب کن.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('خیر'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('بله / مطمئن نیستم'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text(urgent == true
            ? 'لطفاً همین حالا کمک فوری بگیر'
            : 'برای دریافت حمایت تنها نمان'),
        content: Text(
          urgent == true
              ? 'همین حالا با خدمات فوریت‌های محل زندگی‌ات تماس بگیر یا به نزدیک‌ترین مرکز درمانی مراجعه کن. از یک فرد قابل اعتماد بخواه فوراً کنارت بماند و اگر ممکن است وسایل آسیب‌رسان را از دسترس خود دور کن. این برنامه جایگزین ارزیابی فوری متخصص نیست.'
              : 'حتی اگر در همین لحظه خطر فوری احساس نمی‌کنی، این افکار مهم‌اند. امروز با روان‌شناس، روان‌پزشک یا مرکز درمانی تماس بگیر و موضوع را با فرد قابل اعتمادی در میان بگذار. اگر وضعیت تغییر کرد یا احساس کردی ایمنی‌ات در خطر است، فوراً از خدمات اورژانس محل زندگی‌ات کمک بگیر.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('متوجه شدم'),
          ),
        ],
      ),
    );
  }
}
