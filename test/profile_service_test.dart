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

  setUp(() {
    storage = MemorySecureStore();
    repository = ProfileRepository(storage: storage);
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

  test('empty values clear fields and unknown keys are rejected', () async {
    await repository.saveFields({'fullName': 'نام آزمایشی'});
    await repository.saveFields({'fullName': '  '});
    expect((await repository.load()).value('fullName'), '');

    await expectLater(repository.saveFields({'unapprovedField': 'value'}), throwsArgumentError);
    await expectLater(repository.saveFields({'personalNotes': 'x' * 3001}), throwsArgumentError);
  });

  test('mood journal entries are persisted with their notes', () async {
    final firstTime = DateTime.utc(2026, 11, 27, 8);
    final secondTime = DateTime.utc(2026, 11, 28, 8);

    await repository.addMood(mood: 'معمولی', note: 'روز آرامی بود', createdAt: firstTime);
    await repository.addMood(mood: 'خوب', note: 'کمی انرژی بیشتر داشتم', createdAt: secondTime);

    final loaded = await repository.load();
    expect(loaded.moodEntries, hasLength(2));
    expect(loaded.moodEntries.first.mood, 'خوب');
    expect(loaded.moodEntries.first.note, 'کمی انرژی بیشتر داشتم');
    expect(loaded.moodEntries.last.createdAt, firstTime);
  });

  test('deleting the profile does not delete assessment history', () async {
    await repository.saveFields({'fullName': 'نام آزمایشی'});
    await storage.write('ahura.assessment.v1.gad7', '{"assessmentId":"gad7"}');

    await repository.deleteProfile();

    expect(await storage.read(ProfileRepository.storageKey), isNull);
    expect(await storage.read('ahura.assessment.v1.gad7'), isNotNull);
  });
}
