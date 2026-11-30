import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ahura/assessment_session_store.dart';
import 'package:ahura/profile_service.dart';

class MemorySecureStore implements SecureKeyValueStore {
  final Map<String, String> values = {};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async {
    values[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    values.remove(key);
  }

  @override
  Future<Map<String, String>> readAll() async => Map<String, String>.from(values);
}

void main() {
  late MemorySecureStore storage;
  late ProfileRepository repository;
  late AssessmentSessionStore assessmentStore;

  setUp(() {
    storage = MemorySecureStore();
    repository = ProfileRepository(storage: storage);
    assessmentStore = AssessmentSessionStore(storage: storage);
  });

  test('profile fields survive a secure-store round trip', () async {
    await repository.saveFields({
      'fullName': 'کاربر آزمایشی',
      'birthDate': '۱۳۸۰/۰۵/۱۲',
      'city': 'شیراز',
      'concerns': 'مدیریت فشارهای روزمره',
    });

    final loaded = await repository.load();
    expect(loaded.value('fullName'), 'کاربر آزمایشی');
    expect(loaded.value('birthDate'), '۱۳۸۰/۰۵/۱۲');
    expect(loaded.value('city'), 'شیراز');
    expect(loaded.value('concerns'), 'مدیریت فشارهای روزمره');
    expect(loaded.filledFieldCount, 4);
    expect(loaded.completionPercent, 50);
  });

  test('editing one section preserves fields saved in other sections', () async {
    await repository.saveFields({
      'fullName': 'نام آزمایشی',
      'familyStructure': 'خانواده سه نفره',
      'goals': 'بهبود نظم روزانه',
    });
    await repository.saveFields({'city': 'شیراز'});

    final loaded = await repository.load();
    expect(loaded.value('fullName'), 'نام آزمایشی');
    expect(loaded.value('familyStructure'), 'خانواده سه نفره');
    expect(loaded.value('goals'), 'بهبود نظم روزانه');
    expect(loaded.value('city'), 'شیراز');
  });

  test('empty values clear fields and unknown keys or oversized values are rejected', () async {
    await repository.saveFields({'fullName': 'نام آزمایشی'});
    await repository.saveFields({'fullName': '  '});
    expect((await repository.load()).value('fullName'), '');

    await expectLater(repository.saveFields({'unapprovedField': 'value'}), throwsArgumentError);
    await expectLater(repository.saveFields({'personalNotes': 'x' * 3001}), throwsArgumentError);
  });

  test('mood journal entries are persisted newest first with exact timestamps and notes', () async {
    final firstTime = DateTime.utc(2026, 11, 27, 8);
    final secondTime = DateTime.utc(2026, 11, 28, 8);

    await repository.addMood(mood: 'معمولی', note: 'روز آرامی بود', createdAt: firstTime);
    await repository.addMood(mood: 'خوب', note: 'کمی انرژی بیشتر داشتم', createdAt: secondTime);

    final loaded = await repository.load();
    expect(loaded.moodEntries, hasLength(2));
    expect(loaded.moodEntries.first.mood, 'خوب');
    expect(loaded.moodEntries.first.note, 'کمی انرژی بیشتر داشتم');
    expect(loaded.moodEntries.first.createdAt, secondTime);
    expect(loaded.moodEntries.last.createdAt, firstTime);
  });

  test('invalid mood labels and oversized notes are rejected', () async {
    await expectLater(
      repository.addMood(mood: 'نامعتبر'),
      throwsArgumentError,
    );
    await expectLater(
      repository.addMood(mood: 'خوب', note: 'x' * 1001),
      throwsArgumentError,
    );
    expect((await repository.load()).moodEntries, isEmpty);
  });

  test('deleting the profile does not delete real assessment history', () async {
    final started = DateTime.utc(2026, 11, 27, 10);
    await repository.saveFields({'fullName': 'نام آزمایشی'});
    await repository.addMood(mood: 'خوب', createdAt: started);
    await assessmentStore.save(AssessmentSession(
      assessmentId: 'gad7',
      startedAt: started,
      updatedAt: started,
      completedAt: started,
      answers: List<int?>.filled(7, 1),
    ));

    await repository.deleteProfile();

    expect(await storage.read(ProfileRepository.storageKey), isNull);
    final history = await assessmentStore.loadAll();
    expect(history, hasLength(1));
    expect(history.single.assessmentId, 'gad7');
    expect(history.single.answers, List<int?>.filled(7, 1));
  });

  test('personal access and PDF export require profile fields and a saved avatar', () async {
    const personal = {
      'fullName': 'کاربر آزمایشی',
      'birthDate': '۱۳۸۰/۰۵/۱۲',
      'maritalStatus': 'مجرد',
      'education': 'دانشجو',
      'occupation': 'دانشجو',
      'city': 'شیراز',
    };
    await repository.saveFields(personal);
    final profile = await repository.load();
    expect(profile.isPersonalComplete(hasAvatar: false), isFalse);
    expect(profile.isPersonalComplete(hasAvatar: true), isTrue);
    expect(profile.isReadyForPdf(hasAvatar: true), isFalse);
    expect(profile.completionPercentWithAvatar(hasAvatar: true), lessThan(100));

    await repository.addMood(mood: 'خوب');
    await repository.saveFields({
      'familyStructure': 'خانواده سه نفره',
      'livingSituation': 'با خانواده',
      'importantRelationships': 'روابط نزدیک',
      'supportNetwork': 'دوستان',
      'interests': 'مطالعه',
      'selfDescription': 'آرام و پیگیر',
      'strengths': 'مسئولیت‌پذیری',
      'concerns': 'مدیریت فشار',
      'previousSupport': 'نداشته‌ام',
      'goals': 'رشد فردی',
      'preferredSupport': 'تمرین و مطالعه',
      'personalNotes': 'یادداشت',
    });
    final complete = await repository.load();
    expect(complete.isReadyForPdf(hasAvatar: true), isTrue);
    expect(complete.completionPercentWithAvatar(hasAvatar: true), 100);
  });

  test('avatar path persists and is removed with the profile record', () async {
    await repository.saveAvatarPath('/private/app/ahura-profile-avatar.jpg');
    expect(await repository.loadAvatarPath(), '/private/app/ahura-profile-avatar.jpg');
    await repository.deleteProfile();
    expect(await repository.loadAvatarPath(), isNull);
  });

  test('profile serialization rejects unsupported schema and unknown fields', () {
    final now = DateTime.utc(2026, 11, 28);
    expect(
      () => AhuraProfile.fromJson({
        'schemaVersion': 99,
        'values': <String, String>{},
        'createdAt': now.toIso8601String(),
        'updatedAt': now.toIso8601String(),
        'moodEntries': <Object>[],
      }),
      throwsFormatException,
    );
    expect(
      () => AhuraProfile.fromJson({
        'schemaVersion': 1,
        'values': <String, String>{'unknownField': 'value'},
        'createdAt': now.toIso8601String(),
        'updatedAt': now.toIso8601String(),
        'moodEntries': <Object>[],
      }),
      throwsFormatException,
    );
  });

  test('shared JSON fixture matches the profile contract used by Python tooling', () {
    final fixture = File('test/fixtures/flutter_profile_v1.json');
    final decoded = jsonDecode(fixture.readAsStringSync()) as Map<String, dynamic>;
    final profile = AhuraProfile.fromJson(decoded);
    expect(profile.value('fullName'), 'کاربر آزمایشی');
    expect(profile.moodEntries.single.note, 'یادداشت خصوصی حال روزانه');
    expect(profile.toJson()['schemaVersion'], 1);
  });
}
