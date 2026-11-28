/// Immutable catalog and completion rules for Ahura's comprehensive assessments.
///
/// This catalog describes the intended constructs, not approved questionnaire
/// instruments. Standardized scales must be separately licensed and reviewed.
enum AssessmentStatus { notStarted, inProgress, completed }

class AssessmentDefinition {
  const AssessmentDefinition({
    required this.id,
    required this.title,
    required this.construct,
  });

  final String id;
  final String title;
  final String construct;
}

class AssessmentCategoryDefinition {
  const AssessmentCategoryDefinition({
    required this.id,
    required this.title,
    required this.assessments,
  }) : assert(assessments.length == 3);

  final String id;
  final String title;
  final List<AssessmentDefinition> assessments;
}

class AssessmentCategoryProgress {
  const AssessmentCategoryProgress({
    required this.category,
    required this.statusByAssessmentId,
  });

  final AssessmentCategoryDefinition category;
  final Map<String, AssessmentStatus> statusByAssessmentId;

  int get completedCount => category.assessments
      .where((assessment) =>
          statusByAssessmentId[assessment.id] == AssessmentStatus.completed)
      .length;

  int get totalCount => category.assessments.length;

  bool get canGenerateReport => completedCount == totalCount;

  bool get hasStarted => statusByAssessmentId.values
      .any((status) => status != AssessmentStatus.notStarted);

  AssessmentStatus statusOf(String assessmentId) =>
      statusByAssessmentId[assessmentId] ?? AssessmentStatus.notStarted;
}

const ahuraAssessmentCatalog = <AssessmentCategoryDefinition>[
  AssessmentCategoryDefinition(
    id: 'anxiety',
    title: 'اضطراب',
    assessments: [
      AssessmentDefinition(
        id: 'anxiety_worry',
        title: 'نگرانی پایدار',
        construct: 'نگرانی مداوم و دشواری کنترل نگرانی',
      ),
      AssessmentDefinition(
        id: 'anxiety_social',
        title: 'اضطراب اجتماعی',
        construct: 'ترس اجتماعی، اجتناب و اثر بر عملکرد',
      ),
      AssessmentDefinition(
        id: 'anxiety_sensitivity',
        title: 'حساسیت اضطرابی',
        construct: 'برداشت فرد از پیامدهای نشانه‌های اضطرابی',
      ),
    ],
  ),
  AssessmentCategoryDefinition(
    id: 'depression',
    title: 'افسردگی',
    assessments: [
      AssessmentDefinition(
        id: 'depression_symptoms',
        title: 'نشانه‌های خلقی',
        construct: 'خلق پایین و نشانه‌های افسردگی',
      ),
      AssessmentDefinition(
        id: 'depression_rumination',
        title: 'نشخوار فکری',
        construct: 'الگوهای تفکر تکرارشونده و منفی',
      ),
      AssessmentDefinition(
        id: 'depression_function',
        title: 'انگیزه و عملکرد',
        construct: 'لذت، انگیزه و اثر بر عملکرد روزانه',
      ),
    ],
  ),
  AssessmentCategoryDefinition(
    id: 'stress',
    title: 'استرس و فرسودگی',
    assessments: [
      AssessmentDefinition(
        id: 'stress_perceived',
        title: 'استرس ادراک‌شده',
        construct: 'فشارهای ادراک‌شده و منابع تنش',
      ),
      AssessmentDefinition(
        id: 'stress_burnout',
        title: 'فرسودگی',
        construct: 'فرسودگی در زمینه شغلی یا تحصیلی متناسب با فرد',
      ),
      AssessmentDefinition(
        id: 'stress_coping',
        title: 'مقابله و تنظیم هیجان',
        construct: 'راهبردهای مقابله و تنظیم هیجان',
      ),
    ],
  ),
  AssessmentCategoryDefinition(
    id: 'general_mental_health',
    title: 'سلامت عمومی روان',
    assessments: [
      AssessmentDefinition(
        id: 'mental_health_function',
        title: 'عملکرد عمومی روان',
        construct: 'نشانه‌ها و عملکرد روان‌شناختی عمومی',
      ),
      AssessmentDefinition(
        id: 'mental_health_support',
        title: 'حمایت اجتماعی',
        construct: 'حمایت ادراک‌شده از خانواده و شبکه اجتماعی',
      ),
      AssessmentDefinition(
        id: 'mental_health_resilience',
        title: 'تاب‌آوری',
        construct: 'ظرفیت بازیابی و سازگاری پس از دشواری',
      ),
    ],
  ),
];
