import 'dart:convert';
import 'dart:io';

import 'assessment_session_store.dart';

class ProfileFieldDefinition {
  const ProfileFieldDefinition({
    required this.key,
    required this.label,
    required this.hint,
    this.multiline = false,
  });

  final String key;
  final String label;
  final String hint;
  final bool multiline;
}

class ProfileSectionDefinition {
  const ProfileSectionDefinition({
    required this.id,
    required this.title,
    required this.description,
    required this.fields,
  });

  final String id;
  final String title;
  final String description;
  final List<ProfileFieldDefinition> fields;
}

const profileSections = <ProfileSectionDefinition>[
  ProfileSectionDefinition(
    id: 'personal',
    title: 'اطلاعات شخصی',
    description: 'مشخصات پایه و اطلاعاتی که برای شناخت بهتر شرایط زندگی لازم است',
    fields: [
      ProfileFieldDefinition(key: 'fullName', label: 'نام و نام خانوادگی', hint: 'نامی که دوست داری در پرونده ثبت شود'),
      ProfileFieldDefinition(key: 'birthDate', label: 'تاریخ تولد', hint: 'مثلاً ۱۳۸۰/۰۵/۱۲'),
      ProfileFieldDefinition(key: 'gender', label: 'جنسیت (اختیاری)', hint: 'در صورت تمایل وارد کن'),
      ProfileFieldDefinition(key: 'maritalStatus', label: 'وضعیت تأهل', hint: 'مجرد، متأهل یا ترجیح می‌دهم نگویم'),
      ProfileFieldDefinition(key: 'education', label: 'تحصیلات', hint: 'آخرین مقطع یا وضعیت تحصیلی'),
      ProfileFieldDefinition(key: 'occupation', label: 'شغل یا وضعیت فعلی', hint: 'شاغل، دانشجو، خانه‌دار و ...'),
      ProfileFieldDefinition(key: 'city', label: 'شهر محل سکونت', hint: 'فقط نام شهر؛ نشانی دقیق لازم نیست'),
    ],
  ),
  ProfileSectionDefinition(
    id: 'family',
    title: 'خانواده و زندگی',
    description: 'شرایط زندگی، روابط مهم و منابع حمایتی',
    fields: [
      ProfileFieldDefinition(key: 'familyStructure', label: 'ساختار خانواده', hint: 'در صورت تمایل درباره اعضای خانواده بنویس', multiline: true),
      ProfileFieldDefinition(key: 'livingSituation', label: 'شرایط زندگی', hint: 'با چه کسانی زندگی می‌کنی یا شرایط کلی زندگی‌ات چگونه است؟', multiline: true),
      ProfileFieldDefinition(key: 'importantRelationships', label: 'روابط مهم', hint: 'افراد مهم و کیفیت کلی رابطه‌ها', multiline: true),
      ProfileFieldDefinition(key: 'supportNetwork', label: 'افراد حمایتگر', hint: 'در زمان دشواری معمولاً از چه کسی کمک می‌گیری؟', multiline: true),
    ],
  ),
  ProfileSectionDefinition(
    id: 'self',
    title: 'شناخت فردی',
    description: 'نگاه خودت به ویژگی‌ها، علایق و تجربه‌های شخصی',
    fields: [
      ProfileFieldDefinition(key: 'interests', label: 'علایق و سرگرمی‌ها', hint: 'چه چیزهایی برایت لذت‌بخش یا معنادارند؟', multiline: true),
      ProfileFieldDefinition(key: 'selfDescription', label: 'توصیف خودم', hint: 'اگر بخواهی خودت را توصیف کنی، چه می‌گویی؟', multiline: true),
      ProfileFieldDefinition(key: 'strengths', label: 'نقاط قوت و توانمندی‌ها', hint: 'چه توانایی‌هایی در خودت می‌بینی؟', multiline: true),
      ProfileFieldDefinition(key: 'concerns', label: 'دغدغه‌ها و موضوعات مهم', hint: 'چه موضوعاتی این روزها ذهنت را درگیر کرده‌اند؟', multiline: true),
      ProfileFieldDefinition(key: 'previousSupport', label: 'سوابق دریافت حمایت', hint: 'در صورت تمایل، تجربه قبلی مشاوره یا حمایت تخصصی را بنویس', multiline: true),
    ],
  ),
  ProfileSectionDefinition(
    id: 'goals',
    title: 'اهداف و مسیر رشد',
    description: 'چیزهایی که دوست داری روی آن‌ها کار کنی و تغییرهایی که برایت مهم‌اند',
    fields: [
      ProfileFieldDefinition(key: 'goals', label: 'اهداف شخصی', hint: 'دوست داری در چه زمینه‌هایی تغییر یا رشد را تجربه کنی؟', multiline: true),
      ProfileFieldDefinition(key: 'preferredSupport', label: 'نوع همراهی مورد علاقه', hint: 'مثلاً تمرین کوتاه، مطالعه، یادآوری یا گفت‌وگو', multiline: true),
      ProfileFieldDefinition(key: 'personalNotes', label: 'یادداشت‌های تکمیلی', hint: 'هر نکته دیگری که فکر می‌کنی دانستنش مهم است', multiline: true),
    ],
  ),
];

class ProfileMoodEntry {
  const ProfileMoodEntry({
    required this.id,
    required this.mood,
    required this.createdAt,
    this.note = '',
  });

  final String id;
  final String mood;
  final DateTime createdAt;
  final String note;

  Map<String, Object?> toJson() => {
        'id': id,
        'mood': mood,
        'createdAt': createdAt.toUtc().toIso8601String(),
        'note': note,
      };

  factory ProfileMoodEntry.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final mood = json['mood'];
    final createdAt = json['createdAt'];
    final note = json['note'];
    if (id is! String || mood is! String || createdAt is! String ||
        note is! String || note.length > 1000) {
      throw const FormatException('Invalid mood entry.');
    }
    return ProfileMoodEntry(
      id: id,
      mood: mood,
      createdAt: DateTime.parse(createdAt),
      note: note,
    );
  }
}

class AhuraProfile {
  AhuraProfile({
    required Map<String, String> values,
    required this.createdAt,
    required this.updatedAt,
    List<ProfileMoodEntry> moodEntries = const [],
  })  : values = Map.unmodifiable(values),
        moodEntries = List.unmodifiable(moodEntries);

  final Map<String, String> values;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<ProfileMoodEntry> moodEntries;

  String value(String key) => values[key] ?? '';

  int get completionPercent {
    const requiredKeys = [
      'fullName',
      'birthDate',
      'education',
      'occupation',
      'city',
      'selfDescription',
      'concerns',
      'goals',
    ];
    final completed = requiredKeys.where((key) => value(key).trim().isNotEmpty).length;
    return ((completed / requiredKeys.length) * 100).round();
  }

  int completionPercentWithAvatar({required bool hasAvatar}) {
    final requiredFields = profileSections.expand((section) => section.fields).where((field) => !(sectionIsPersonal(field.key) && field.key == 'gender')).toList(growable: false);
    final completedFields = requiredFields.where((field) => value(field.key).trim().isNotEmpty).length;
    final completedSections = moodEntries.isNotEmpty ? 1 : 0;
    return (((completedFields + (hasAvatar ? 1 : 0) + completedSections) / (requiredFields.length + 2)) * 100).round();
  }

  bool isPersonalComplete({required bool hasAvatar}) {
    const requiredKeys = ['fullName', 'birthDate', 'maritalStatus', 'education', 'occupation', 'city'];
    return hasAvatar && requiredKeys.every((key) => value(key).trim().isNotEmpty);
  }
  bool sectionIsPersonal(String key) => profileSections.firstWhere((section) => section.fields.any((field) => field.key == key)).id == 'personal';

  bool isReadyForPdf({required bool hasAvatar}) {
    if (!isPersonalComplete(hasAvatar: hasAvatar) || moodEntries.isEmpty) return false;
    for (final section in profileSections) {
      for (final field in section.fields) {
        if (section.id == 'personal' && field.key == 'gender') continue;
        if (value(field.key).trim().isEmpty) return false;
      }
    }
    return true;
  }
  int get filledFieldCount =>
      profileSections.expand((section) => section.fields)
          .where((field) => value(field.key).trim().isNotEmpty).length;

  Map<String, Object?> toJson() => {
        'schemaVersion': 1,
        'values': values,
        'createdAt': createdAt.toUtc().toIso8601String(),
        'updatedAt': updatedAt.toUtc().toIso8601String(),
        'moodEntries': moodEntries.map((entry) => entry.toJson()).toList(),
      };

  factory AhuraProfile.empty({DateTime? now}) {
    final instant = (now ?? DateTime.now()).toUtc();
    return AhuraProfile(
      values: const {},
      createdAt: instant,
      updatedAt: instant,
    );
  }

  factory AhuraProfile.fromJson(Map<String, dynamic> json) {
    if (json['schemaVersion'] != 1 ||
        json['values'] is! Map ||
        json['createdAt'] is! String ||
        json['updatedAt'] is! String ||
        json['moodEntries'] is! List) {
      throw const FormatException('Invalid profile record.');
    }
    final rawValues = json['values'] as Map;
    final values = <String, String>{};
    for (final entry in rawValues.entries) {
      if (entry.key is! String || entry.value is! String) {
        throw const FormatException('Invalid profile field.');
      }
      values[entry.key as String] = entry.value as String;
    }
    final allowedKeys = profileSections
        .expand((section) => section.fields)
        .map((field) => field.key)
        .toSet();
    if (values.keys.any((key) => !allowedKeys.contains(key)) ||
        values.values.any((value) => value.length > 3000)) {
      throw const FormatException('Profile contains unsupported data.');
    }
    final rawMoods = json['moodEntries'] as List;
    if (rawMoods.length > 1000) {
      throw const FormatException('Too many mood entries.');
    }
    return AhuraProfile(
      values: values,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      moodEntries: rawMoods
          .map((entry) {
            if (entry is! Map<String, dynamic>) {
              throw const FormatException('Invalid mood entry.');
            }
            return ProfileMoodEntry.fromJson(entry);
          })
          .toList(growable: false),
    );
  }

  AhuraProfile copyWith({
    Map<String, String>? values,
    DateTime? updatedAt,
    List<ProfileMoodEntry>? moodEntries,
  }) =>
      AhuraProfile(
        values: values ?? this.values,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        moodEntries: moodEntries ?? this.moodEntries,
      );
}

class ProfileRepository {
  ProfileRepository({required SecureKeyValueStore storage}) : _storage = storage;

  static const storageKey = 'ahura.profile.v1.record';
  static const avatarStorageKey = 'ahura.profile.avatar.path';
  final SecureKeyValueStore _storage;

  Future<AhuraProfile> load() async {
    final encoded = await _storage.read(storageKey);
    if (encoded == null) return AhuraProfile.empty();
    final decoded = jsonDecode(encoded);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid saved profile.');
    }
    return AhuraProfile.fromJson(decoded);
  }

  Future<String?> loadAvatarPath() => _storage.read(avatarStorageKey);
  Future<void> saveAvatarPath(String path) => _storage.write(avatarStorageKey, path);
  Future<AhuraProfile> saveFields(Map<String, String> changes) async {
    final current = await load();
    final allowedKeys = profileSections
        .expand((section) => section.fields)
        .map((field) => field.key)
        .toSet();
    if (changes.keys.any((key) => !allowedKeys.contains(key)) ||
        changes.values.any((value) => value.length > 3000)) {
      throw ArgumentError('Unsupported profile field or value is too long.');
    }
    final values = Map<String, String>.from(current.values);
    for (final entry in changes.entries) {
      final value = entry.value.trim();
      if (value.isEmpty) {
        values.remove(entry.key);
      } else {
        values[entry.key] = value;
      }
    }
    final updated = current.copyWith(values: values, updatedAt: DateTime.now().toUtc());
    await _write(updated);
    return updated;
  }

  Future<AhuraProfile> addMood({
    required String mood,
    String note = '',
    DateTime? createdAt,
  }) async {
    const allowedMoods = ['خیلی خوب', 'خوب', 'معمولی', 'گرفته', 'سخت'];
    if (!allowedMoods.contains(mood) || note.length > 1000) {
      throw ArgumentError('Invalid mood entry.');
    }
    final current = await load();
    final now = (createdAt ?? DateTime.now()).toUtc();
    final entry = ProfileMoodEntry(
      id: now.microsecondsSinceEpoch.toString(),
      mood: mood,
      createdAt: now,
      note: note.trim(),
    );
    final moods = [entry, ...current.moodEntries].take(1000).toList(growable: false);
    final updated = current.copyWith(moodEntries: moods, updatedAt: now);
    await _write(updated);
    return updated;
  }

  Future<void> deleteProfile() async {
    final avatarPath = await _storage.read(avatarStorageKey);
    if (avatarPath != null) {
      final avatar = File(avatarPath);
      if (await avatar.exists()) await avatar.delete();
    }
    await _storage.delete(storageKey);
    await _storage.delete(avatarStorageKey);
  }

  Future<void> _write(AhuraProfile profile) =>
      _storage.write(storageKey, jsonEncode(profile.toJson()));
}
