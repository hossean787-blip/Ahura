/// Original exploratory item bank for Ahura's 12 assessment pathways.
///
/// These items are newly authored prompts, NOT standardized or validated scales.
/// Do not present clinical cutoffs, diagnoses, norms, or treatment decisions from
/// these scores. Clinical interpretation requires qualified review and pilot data.
enum ExploratoryResponseFrequency { never, rarely, sometimes, often, almostAlways }

class ExploratoryAssessment {
  const ExploratoryAssessment({
    required this.id,
    required this.title,
    required this.categoryId,
    required this.intro,
    required this.items,
    this.contextGate,
    this.reverseScoredItemIndexes = const <int>{},
  });

  final String id;
  final String title;
  final String categoryId;
  final String intro;
  final List<String> items;
  final String? contextGate;
  /// Zero-based items that are positively phrased and need reverse scoring
  /// when calculating a difficulty-oriented descriptive index.
  final Set<int> reverseScoredItemIndexes;

  int get maximumScore => items.length * 4;

  int scoreForResponses(List<int> responses) {
    if (responses.length != items.length ||
        responses.any((value) => value < 0 || value > 4) ||
        reverseScoredItemIndexes.any((index) => index < 0 || index >= items.length)) {
      throw ArgumentError('Invalid response set for $id');
    }
    return responses.asMap().entries.fold<int>(
      0,
      (total, entry) => total + (reverseScoredItemIndexes.contains(entry.key)
          ? 4 - entry.value
          : entry.value),
    );
  }
}

const exploratoryResponseLabels = <String>[
  'هرگز',
  'به‌ندرت',
  'گاهی',
  'اغلب',
  'تقریباً همیشه',
];

const ahuraExploratoryAssessments = <ExploratoryAssessment>[
  ExploratoryAssessment(
    id: 'anxiety_worry',
    title: 'الگوی نگرانی پایدار',
    categoryId: 'anxiety',
    intro: 'در دو هفته گذشته، تجربه نگرانی و اثر آن بر تمرکز و آرامش خود را در نظر بگیر.',
    items: [
      'ذهنم حتی در زمان استراحت درگیر احتمال پیش‌آمدن مشکلات می‌شود.',
      'پس از حل یک مسئله، نگرانی درباره موضوع دیگری جای آن را می‌گیرد.',
      'برای متوقف‌کردن زنجیره افکار نگران‌کننده به دشواری می‌افتم.',
      'پیش از داشتن اطلاعات کافی، پیامدهای منفی را در ذهنم مرور می‌کنم.',
      'نگرانی باعث می‌شود تمرکزم روی کاری که اکنون انجام می‌دهم کم شود.',
      'برای اطمینان‌گرفتن درباره موضوعات نامطمئن، بارها بررسی یا سؤال می‌کنم.',
    ],
  ),
  ExploratoryAssessment(
    id: 'anxiety_social',
    title: 'تجربه موقعیت‌های اجتماعی',
    categoryId: 'anxiety',
    intro: 'در دو هفته گذشته، موقعیت‌های تعامل، صحبت‌کردن یا دیده‌شدن در جمع را در نظر بگیر.',
    items: [
      'پیش از صحبت در جمع، مدت زیادی نگران قضاوت دیگران می‌شوم.',
      'به دلیل نگرانی از ارزیابی دیگران، از شروع گفت‌وگو خودداری می‌کنم.',
      'هنگام تعامل اجتماعی، بیش از اندازه رفتار و حرف‌های خودم را زیر نظر می‌گیرم.',
      'پس از یک گفت‌وگو، بارها حرف‌هایم را مرور می‌کنم و از خودم ایراد می‌گیرم.',
      'ترس از اشتباه‌کردن، بیان نظر واقعی‌ام را دشوار می‌کند.',
      'برای دوری از ناراحتی اجتماعی، بعضی فرصت‌های مهم را از دست می‌دهم.',
    ],
  ),
  ExploratoryAssessment(
    id: 'anxiety_sensitivity',
    title: 'برداشت از نشانه‌های اضطراب',
    categoryId: 'anxiety',
    intro: 'در دو هفته گذشته، برداشت و واکنش خود را نسبت به نشانه‌های بدنی و ذهنی اضطراب در نظر بگیر.',
    items: [
      'وقتی ضربان قلبم تند می‌شود، نگران می‌شوم که اتفاق خطرناکی در حال رخ‌دادن است.',
      'احساس سرگیجه یا سبکی سر را نشانه از دست‌دادن کنترل می‌دانم.',
      'از اینکه دیگران متوجه لرزش یا آشفتگی من شوند، می‌ترسم.',
      'وقتی تمرکزم به‌هم می‌ریزد، نگران آسیب‌دیدن توانایی ذهنی‌ام می‌شوم.',
      'برای جلوگیری از تجربه نشانه‌های اضطراب، بعضی فعالیت‌ها را کنار می‌گذارم.',
      'تغییرات بدنی ناشی از هیجان، بیش از خود موقعیت مرا نگران می‌کند.',
    ],
  ),
  ExploratoryAssessment(
    id: 'depression_symptoms',
    title: 'تجربه خلق و هیجان',
    categoryId: 'depression',
    intro: 'در دو هفته گذشته، تغییرات خلقی و هیجانی خود را در نظر بگیر.',
    items: [
      'بخش زیادی از روز احساس دل‌گرفتگی یا سنگینی عاطفی داشته‌ام.',
      'نگاه امیدوارانه به روزها و اتفاق‌های پیش رو برایم دشوار بوده است.',
      'احساس تنهایی یا جداافتادگی عاطفی داشته‌ام، حتی وقتی دیگران حضور داشته‌اند.',
      'اتفاق‌های معمولی بیش از گذشته مرا ناراحت یا فرسوده کرده‌اند.',
      'برای تجربه احساسات خوشایند یا آرامش، به دشواری افتاده‌ام.',
      'تغییرات خلقی‌ام بر ارتباط من با اطرافیان اثر گذاشته است.',
    ],
  ),
  ExploratoryAssessment(
    id: 'depression_rumination',
    title: 'چرخه افکار تکرارشونده',
    categoryId: 'depression',
    intro: 'در دو هفته گذشته، نحوه برگشت ذهن به تجربه‌ها و افکار ناخوشایند را در نظر بگیر.',
    items: [
      'پس از یک اتفاق ناخوشایند، ذهنم بارها به همان صحنه برمی‌گردد.',
      'به جای یافتن قدم بعدی، مدت زیادی درباره علت ناراحتی فکر می‌کنم.',
      'اشتباه‌های گذشته را بارها مرور می‌کنم، حتی وقتی امکان تغییرشان نیست.',
      'افکار انتقادی درباره خودم به‌سختی از ذهنم کنار می‌روند.',
      'در زمان انجام کارهای دیگر نیز درگیر تحلیل دوباره اتفاق‌های ناراحت‌کننده می‌شوم.',
      'فکرکردن مکرر به مشکلات، انرژی لازم برای اقدام عملی را از من می‌گیرد.',
    ],
  ),
  ExploratoryAssessment(
    id: 'depression_function',
    title: 'انگیزه، لذت و عملکرد روزانه',
    categoryId: 'depression',
    intro: 'در دو هفته گذشته، شروع فعالیت‌ها، لذت‌بردن و انجام مسئولیت‌های روزانه را در نظر بگیر.',
    items: [
      'شروع‌کردن کارهایی که برایم مهم‌اند دشوار شده است.',
      'فعالیت‌هایی که قبلاً برایم لذت‌بخش بودند، کمتر برایم جذاب‌اند.',
      'انجام مسئولیت‌های روزمره بیش از توان معمولم انرژی می‌گیرد.',
      'کارها را به تعویق می‌اندازم، حتی وقتی می‌دانم انجامشان ضروری است.',
      'برای مراقبت از نیازهای پایه خود مانند خواب، غذا یا نظم روزانه مشکل داشته‌ام.',
      'کاهش انگیزه باعث شده از برنامه‌ها یا ارتباط‌های مهم فاصله بگیرم.',
    ],
  ),
  ExploratoryAssessment(
    id: 'stress_perceived',
    title: 'فشارهای ادراک‌شده زندگی',
    categoryId: 'stress',
    intro: 'در دو هفته گذشته، میزان فشار، پیش‌بینی‌پذیری و احساس کنترل بر امور زندگی را در نظر بگیر.',
    items: [
      'احساس کرده‌ام اتفاق‌های مهم زندگی از کنترل من خارج شده‌اند.',
      'تعداد مسئولیت‌ها و خواسته‌ها بیشتر از ظرفیت فعلی من بوده است.',
      'در برابر تغییرات پیش‌بینی‌نشده، به‌سرعت احساس آشفتگی می‌کنم.',
      'برای رسیدگی به امور مهم، زمان و فرصت کافی در اختیار نداشته‌ام.',
      'حتی پس از پایان کارها، ذهنم همچنان در حالت آماده‌باش باقی می‌ماند.',
      'احساس کرده‌ام منابع و حمایت کافی برای کنارآمدن با فشارها ندارم.',
    ],
  ),
  ExploratoryAssessment(
    id: 'stress_burnout',
    title: 'خستگی و فرسودگی در فعالیت',
    categoryId: 'stress',
    intro: 'اگر در دو هفته گذشته کار، تحصیل یا مسئولیت مستمر داشته‌ای، همان زمینه را در نظر بگیر.',
    contextGate: 'این ارزیابی برای افرادی است که در حال حاضر مسئولیت شغلی، تحصیلی یا مراقبتی مستمر دارند.',
    items: [
      'پس از فعالیت‌های روزمره، خستگی‌ام با استراحت معمول برطرف نمی‌شود.',
      'برای شروع روز کاری یا تحصیلی، انرژی روانی کمی احساس می‌کنم.',
      'نسبت به فعالیتی که انجام می‌دهم، احساس فاصله یا بی‌علاقگی پیدا کرده‌ام.',
      'فشار مسئولیت‌ها باعث شده کیفیت کار یا یادگیری‌ام افت کند.',
      'احساس می‌کنم فرصت کافی برای بازیابی انرژی میان مسئولیت‌ها ندارم.',
      'فعالیت مستمر، بر کیفیت زندگی شخصی یا روابط من اثر منفی گذاشته است.',
    ],
  ),
  ExploratoryAssessment(
    id: 'stress_coping',
    title: 'مقابله و تنظیم هیجان',
    categoryId: 'stress',
    intro: 'در دو هفته گذشته، شیوه مواجهه با هیجان‌های دشوار و موقعیت‌های فشارزا را در نظر بگیر.',
    reverseScoredItemIndexes: {0, 1, 2, 3, 4, 5},
    items: [
      'وقتی هیجان شدیدی دارم، پیش از واکنش‌ نشان‌دادن مکث می‌کنم.',
      'می‌توانم احساس خود را نام‌گذاری کنم و بفهمم چه چیزی آن را برانگیخته است.',
      'هنگام فشار، مسئله را به گام‌های کوچک‌تر و قابل انجام تقسیم می‌کنم.',
      'وقتی به‌تنهایی از پس مسئله برنمی‌آیم، از فرد مناسبی کمک می‌خواهم.',
      'برای آرام‌شدن از روش‌هایی استفاده می‌کنم که به خودم یا دیگران آسیب نمی‌زنند.',
      'پس از یک تجربه دشوار، می‌توانم به‌تدریج به فعالیت‌های معمول برگردم.',
    ],
  ),
  ExploratoryAssessment(
    id: 'mental_health_function',
    title: 'عملکرد و تعادل روان‌شناختی',
    categoryId: 'general_mental_health',
    intro: 'در دو هفته گذشته، کیفیت عملکرد روزانه، روابط و مراقبت از خود را در نظر بگیر.',
    reverseScoredItemIndexes: {0, 1, 2, 3, 4},
    items: [
      'توانسته‌ام مسئولیت‌های اصلی روزانه‌ام را در حد انتظار انجام دهم.',
      'در بیشتر روزها میان کار، استراحت و نیازهای شخصی تعادل داشته‌ام.',
      'توانسته‌ام در ارتباط با دیگران، نیازها و مرزهای خود را بیان کنم.',
      'هنگام روبه‌روشدن با مسئله، معمولاً می‌توانم قدم بعدی را مشخص کنم.',
      'به‌اندازه کافی برای خواب، تغذیه و مراقبت از خود وقت گذاشته‌ام.',
      'مشکلات روانی یا هیجانی، فعالیت‌های مهم زندگی‌ام را مختل کرده‌اند.',
    ],
  ),
  ExploratoryAssessment(
    id: 'mental_health_support',
    title: 'دسترسی به حمایت اجتماعی',
    categoryId: 'general_mental_health',
    intro: 'در دو هفته گذشته، تجربه دریافت حمایت عاطفی و عملی از اطرافیان را در نظر بگیر.',
    reverseScoredItemIndexes: {0, 1, 2, 3, 4},
    items: [
      'فردی را دارم که بتوانم بدون ترس از قضاوت با او صحبت کنم.',
      'وقتی به کمک عملی نیاز دارم، می‌دانم از چه کسی درخواست کنم.',
      'احساس می‌کنم اطرافیان مهم زندگی‌ام به نگرانی‌هایم توجه می‌کنند.',
      'در زمان دشواری، می‌توانم حمایت مناسب را بپذیرم.',
      'در روابط مهم زندگی‌ام احساس احترام و امنیت می‌کنم.',
      'با وجود حضور دیگران، اغلب احساس می‌کنم هیچ پشتیبانی در دسترس ندارم.',
    ],
  ),
  ExploratoryAssessment(
    id: 'mental_health_resilience',
    title: 'بازیابی و سازگاری',
    categoryId: 'general_mental_health',
    intro: 'در دو هفته گذشته و با توجه به دشواری‌های اخیر، توانایی سازگاری و بازیابی خود را در نظر بگیر.',
    reverseScoredItemIndexes: {0, 1, 2, 3, 4, 5},
    items: [
      'پس از یک روز دشوار، معمولاً می‌توانم به‌تدریج تعادل خود را بازیابم.',
      'وقتی برنامه‌ها تغییر می‌کنند، می‌توانم راه دیگری برای ادامه پیدا کنم.',
      'از تجربه‌های سخت، نکته‌ای برای مواجهه بهتر در آینده پیدا می‌کنم.',
      'در شرایط نامطمئن، می‌توانم روی گام‌های کوچک و در دسترس تمرکز کنم.',
      'وقتی شکست می‌خورم، می‌توانم بدون سرزنش شدید خود دوباره تلاش کنم.',
      'برای عبور از دشواری‌ها، نقاط قوت یا منابع حمایتی خود را به یاد می‌آورم.',
    ],
  ),
];

bool isExploratoryAssessmentCatalogValid() {
  if (ahuraExploratoryAssessments.length != 12) return false;
  final ids = ahuraExploratoryAssessments.map((item) => item.id).toSet();
  if (ids.length != 12) return false;
  const categoryIds = {
    'anxiety',
    'depression',
    'stress',
    'general_mental_health',
  };
  for (final categoryId in categoryIds) {
    final categoryItems = ahuraExploratoryAssessments
        .where((item) => item.categoryId == categoryId)
        .toList();
    if (categoryItems.length != 3 ||
        categoryItems.any((item) => item.items.length != 6)) {
      return false;
    }
  }
  return ahuraExploratoryAssessments.every(
    (item) => item.items.every((question) => question.trim().isNotEmpty),
  );
}
