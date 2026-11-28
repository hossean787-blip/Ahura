/// Versioned catalog for Ahura's adult self-understanding pathways.
/// Constructs are exploratory domains, not diagnostic categories or validated tests.
enum AssessmentStatus { notStarted, inProgress, completed }

class AssessmentDefinition {
  const AssessmentDefinition({required this.id, required this.title, required this.construct});
  final String id;
  final String title;
  final String construct;
}

class AssessmentCategoryDefinition {
  const AssessmentCategoryDefinition({required this.id, required this.title, required this.description, this.assessments = const <AssessmentDefinition>[], required this.iconKey});
  final String id;
  final String title;
  final String description;
  final List<AssessmentDefinition> assessments;
  final String iconKey;
}

class AssessmentCategoryProgress {
  const AssessmentCategoryProgress({required this.category, required this.statusByAssessmentId});
  final AssessmentCategoryDefinition category;
  final Map<String, AssessmentStatus> statusByAssessmentId;
  int get completedCount => category.assessments.where((a) => statusByAssessmentId[a.id] == AssessmentStatus.completed).length;
  int get totalCount => category.assessments.length;
  bool get canGenerateReport => completedCount == totalCount;
  bool get hasStarted => statusByAssessmentId.values.any((s) => s != AssessmentStatus.notStarted);
  AssessmentStatus statusOf(String id) => statusByAssessmentId[id] ?? AssessmentStatus.notStarted;
}

const ahuraAssessmentCatalog = <AssessmentCategoryDefinition>[
  AssessmentCategoryDefinition(id:'anxiety', title:'اضطراب و ترس', description:'شناخت نگرانی، ترس و واکنش‌های اضطرابی', iconKey:'waves', assessments:[
    AssessmentDefinition(id:'anxiety_worry', title:'نگرانی پایدار', construct:'تداوم نگرانی، عدم‌قطعیت و اثر آن بر تمرکز'),
    AssessmentDefinition(id:'anxiety_social', title:'موقعیت‌های اجتماعی', construct:'ترس از ارزیابی، اجتناب و تعامل اجتماعی'),
    AssessmentDefinition(id:'anxiety_sensitivity', title:'واکنش به نشانه‌های اضطراب', construct:'برداشت از نشانه‌های بدنی و ذهنی اضطراب'),
  ]),
  AssessmentCategoryDefinition(id:'depression', title:'افسردگی و خلق', description:'بررسی خلق، افکار تکرارشونده و انگیزه', iconKey:'cloud'),
  AssessmentCategoryDefinition(id:'stress', title:'استرس و فرسودگی', description:'شناخت فشارهای روزمره و منابع بازیابی', iconKey:'leaf'),
  AssessmentCategoryDefinition(id:'relationships', title:'روابط عاطفی و بین‌فردی', description:'شناخت صمیمیت، اعتماد و شیوه ارتباط', iconKey:'heart'),
  AssessmentCategoryDefinition(id:'self_esteem', title:'عزت‌نفس و خودشناسی', description:'بررسی ارزشمندی، خودپنداره و هویت', iconKey:'user'),
  AssessmentCategoryDefinition(id:'emotion', title:'تنظیم هیجان', description:'شناخت و مدیریت هیجان‌ها و تکانه‌ها', iconKey:'sun'),
  AssessmentCategoryDefinition(id:'sleep', title:'خواب و انرژی', description:'بررسی کیفیت خواب، خستگی و بازیابی', iconKey:'moon'),
  AssessmentCategoryDefinition(id:'cognition', title:'تمرکز و عملکرد شناختی', description:'توجه، حافظه کاری و برنامه‌ریزی روزمره', iconKey:'brain'),
  AssessmentCategoryDefinition(id:'trauma', title:'تجربه‌های دشوار و تروما', description:'بررسی احساس امنیت و پیامدهای تجربه‌های دشوار با رویکرد حساس به تروما', iconKey:'shield'),
  AssessmentCategoryDefinition(id:'grief', title:'سوگ و تغییرات زندگی', description:'شناخت سازگاری با فقدان و تغییرهای مهم', iconKey:'flower'),
  AssessmentCategoryDefinition(id:'body_image', title:'تصویر بدنی و رفتارهای خوردن', description:'شناخت رابطه با بدن، غذا و عادت‌های خوردن بدون قضاوت', iconKey:'balance'),
  AssessmentCategoryDefinition(id:'resilience', title:'تاب‌آوری و رشد فردی', description:'شناخت منابع حمایت، معنا و سازگاری', iconKey:'sprout'),
];

const _extraAssessments = <String, List<AssessmentDefinition>>{
  'depression': [
    AssessmentDefinition(id:'depression_symptoms',title:'تجربه خلق و هیجان',construct:'خلق پایین و تجربه هیجان‌های ناخوشایند'),
    AssessmentDefinition(id:'depression_rumination',title:'چرخه افکار تکرارشونده',construct:'نشخوار و درگیری ذهنی با تجربه‌های منفی'),
    AssessmentDefinition(id:'depression_function',title:'انگیزه، لذت و عملکرد',construct:'انگیزه، لذت و کارکرد روزمره'),
  ],
  'stress': [
    AssessmentDefinition(id:'stress_perceived',title:'فشارهای روزمره',construct:'فشار ادراک‌شده و پیش‌بینی‌پذیری زندگی'),
    AssessmentDefinition(id:'stress_burnout',title:'فرسودگی شغلی و تحصیلی',construct:'خستگی و فاصله‌گیری در زمینه کار یا تحصیل'),
    AssessmentDefinition(id:'stress_coping',title:'مقابله و بازیابی',construct:'راهبردهای مقابله و تنظیم فشار'),
  ],
  'relationships': [
    AssessmentDefinition(id:'relationships_attachment',title:'امنیت و دلبستگی',construct:'اعتماد، نزدیکی و امنیت در روابط'),
    AssessmentDefinition(id:'relationships_communication',title:'ارتباط و مرزبندی',construct:'بیان نیاز، گوش‌دادن و مرزهای سالم'),
    AssessmentDefinition(id:'relationships_conflict',title:'تعارض و ترمیم رابطه',construct:'مدیریت اختلاف و بازسازی ارتباط'),
  ],
  'self_esteem': [
    AssessmentDefinition(id:'self_esteem_worth',title:'ارزشمندی شخصی',construct:'احساس ارزش مستقل از عملکرد و تأیید دیگران'),
    AssessmentDefinition(id:'self_esteem_concept',title:'خودپنداره و پذیرش خود',construct:'شناخت و پذیرش ویژگی‌های خود'),
    AssessmentDefinition(id:'self_esteem_identity',title:'هویت و جهت شخصی',construct:'ارزش‌ها، نقش‌ها و پیوستگی هویت'),
  ],
  'emotion': [
    AssessmentDefinition(id:'emotion_awareness',title:'شناخت هیجان',construct:'تشخیص و نام‌گذاری هیجان‌ها'),
    AssessmentDefinition(id:'emotion_regulation',title:'تنظیم و تحمل هیجان',construct:'مدیریت شدت هیجان و بازیابی تعادل'),
    AssessmentDefinition(id:'emotion_impulse',title:'تکانشگری و خشم',construct:'مکث، کنترل تکانه و بیان خشم'),
  ],
  'sleep': [
    AssessmentDefinition(id:'sleep_quality',title:'کیفیت خواب',construct:'پیوستگی، رضایت و ترمیم‌کنندگی خواب'),
    AssessmentDefinition(id:'sleep_routine',title:'عادت‌ها و دشواری خواب',construct:'روال خواب و عوامل مختل‌کننده'),
    AssessmentDefinition(id:'sleep_energy',title:'خستگی و انرژی روزانه',construct:'انرژی، خواب‌آلودگی و بازیابی'),
  ],
  'cognition': [
    AssessmentDefinition(id:'cognition_attention',title:'توجه و تمرکز',construct:'حفظ توجه و مدیریت حواس‌پرتی'),
    AssessmentDefinition(id:'cognition_memory',title:'حافظه کاری',construct:'نگهداری و به‌روزرسانی اطلاعات'),
    AssessmentDefinition(id:'cognition_planning',title:'برنامه‌ریزی و تصمیم‌گیری',construct:'سازمان‌دهی، انعطاف و تصمیم‌گیری'),
  ],
  'trauma': [
    AssessmentDefinition(id:'trauma_reactions',title:'واکنش به تجربه دشوار',construct:'واکنش‌های هیجانی و یادآوری ناخواسته'),
    AssessmentDefinition(id:'trauma_safety',title:'احساس امنیت و اعتماد',construct:'امنیت فعلی، مرزها و اعتماد'),
    AssessmentDefinition(id:'trauma_adaptation',title:'سازگاری و حمایت',construct:'منابع سازگاری و نیاز به حمایت'),
  ],
  'grief': [
    AssessmentDefinition(id:'grief_loss',title:'تجربه فقدان',construct:'واکنش‌های هیجانی و شناختی به فقدان'),
    AssessmentDefinition(id:'grief_adjustment',title:'سازگاری با تغییر',construct:'بازتنظیم زندگی پس از تغییر مهم'),
    AssessmentDefinition(id:'grief_meaning',title:'معنا و پیوند ادامه‌دار',construct:'حفظ معنا و پیوند با خاطره در کنار زندگی جاری'),
  ],
  'body_image': [
    AssessmentDefinition(id:'body_image_satisfaction',title:'تصویر و پذیرش بدن',construct:'رضایت، احترام و نگرش به بدن'),
    AssessmentDefinition(id:'body_image_food',title:'رابطه با غذا',construct:'انعطاف و تجربه هیجانی پیرامون غذا'),
    AssessmentDefinition(id:'body_image_patterns',title:'الگوهای خوردن',construct:'آگاهی از عادت‌ها و زمینه‌های خوردن'),
  ],
  'resilience': [
    AssessmentDefinition(id:'mental_health_support',title:'حمایت اجتماعی',construct:'دسترسی و استفاده از حمایت'),
    AssessmentDefinition(id:'mental_health_resilience',title:'توان مقابله و بازیابی',construct:'انعطاف و بازیابی پس از دشواری'),
    AssessmentDefinition(id:'resilience_meaning',title:'معنا و رضایت از زندگی',construct:'ارزش‌ها، معنا و جهت رشد'),
  ],
};

List<AssessmentDefinition> assessmentsForCategory(AssessmentCategoryDefinition category) =>
    category.assessments.isNotEmpty ? category.assessments : _extraAssessments[category.id] ?? const [];

List<AssessmentCategoryDefinition> get completeAssessmentCatalog =>
    ahuraAssessmentCatalog.map((c) => c.assessments.isNotEmpty ? c : AssessmentCategoryDefinition(
      id:c.id, title:c.title, description:c.description, iconKey:c.iconKey,
      assessments:_extraAssessments[c.id] ?? const [],
    )).toList(growable:false);
