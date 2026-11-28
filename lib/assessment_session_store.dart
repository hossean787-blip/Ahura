import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Minimal key-value contract keeps the domain layer testable.
abstract interface class SecureKeyValueStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
  Future<Map<String, String>> readAll();
}

class FlutterSecureKeyValueStore implements SecureKeyValueStore {
  FlutterSecureKeyValueStore([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);

  @override
  Future<Map<String, String>> readAll() => _storage.readAll();
}

class AssessmentSession {
  AssessmentSession({
    required this.assessmentId,
    required this.startedAt,
    required this.updatedAt,
    required List<int?> answers,
    this.completedAt,
    this.schemaVersion = 1,
  }) : answers = List<int?>.unmodifiable(answers) {
    if (!_validId(assessmentId)) {
      throw ArgumentError.value(assessmentId, 'assessmentId');
    }
    if (schemaVersion != 1) {
      throw ArgumentError.value(schemaVersion, 'schemaVersion');
    }
    if (this.answers.isEmpty || this.answers.length > 1000) {
      throw ArgumentError('A session must contain between 1 and 1000 items.');
    }
    if (this.answers.any((answer) =>
        answer != null && (answer < 0 || answer > 3))) {
      throw ArgumentError('Answer values must be between 0 and 3.');
    }
    if (startedAt.isAfter(updatedAt)) {
      throw ArgumentError('Session update cannot predate its start.');
    }
    final completionTime = this.completedAt;
    if (completionTime != null &&
        (completionTime.isBefore(startedAt) ||
            completionTime.isBefore(updatedAt))) {
      throw ArgumentError('Completion cannot predate the latest session update.');
    }
    if (completedAt != null && this.answers.any((answer) => answer == null)) {
      throw ArgumentError('A completed session cannot contain unanswered items.');
    }
  }

  final String assessmentId;
  final DateTime startedAt;
  final DateTime updatedAt;
  final DateTime? completedAt;
  final List<int?> answers;
  final int schemaVersion;

  bool get isCompleted => completedAt != null;

  Map<String, Object?> toJson() => {
        'schemaVersion': schemaVersion,
        'assessmentId': assessmentId,
        'startedAt': startedAt.toUtc().toIso8601String(),
        'updatedAt': updatedAt.toUtc().toIso8601String(),
        'completedAt': completedAt?.toUtc().toIso8601String(),
        'answers': answers,
      };

  factory AssessmentSession.fromJson(Map<String, dynamic> json) {
    final rawAnswers = json['answers'];
    if (rawAnswers is! List) {
      throw const FormatException('Invalid assessment answers.');
    }
    return AssessmentSession(
      schemaVersion: json['schemaVersion'] as int? ?? 0,
      assessmentId: json['assessmentId'] as String,
      startedAt: DateTime.parse(json['startedAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      completedAt: json['completedAt'] == null
          ? null
          : DateTime.parse(json['completedAt'] as String),
      answers: rawAnswers
          .map<int?>((value) => value == null ? null : value as int)
          .toList(growable: false),
    );
  }
}

class AssessmentSessionStore {
  AssessmentSessionStore({required SecureKeyValueStore storage})
      : _storage = storage;

  static const _prefix = 'ahura.assessment.v1.';
  final SecureKeyValueStore _storage;

  String _key(String id) {
    if (!_validId(id)) {
      throw ArgumentError.value(id, 'assessmentId');
    }
    return '$_prefix$id';
  }

  Future<void> save(AssessmentSession session) async {
    await _storage.write(_key(session.assessmentId), jsonEncode(session.toJson()));
  }

  Future<AssessmentSession?> load(String assessmentId) async {
    final encoded = await _storage.read(_key(assessmentId));
    if (encoded == null) return null;
    final decoded = jsonDecode(encoded);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid saved assessment session.');
    }
    return AssessmentSession.fromJson(decoded);
  }

  Future<void> delete(String assessmentId) =>
      _storage.delete(_key(assessmentId));

  Future<void> deleteAll() async {
    final values = await _storage.readAll();
    for (final key in values.keys.where((key) => key.startsWith(_prefix))) {
      await _storage.delete(key);
    }
  }

  Future<List<AssessmentSession>> loadAll() async {
    final values = await _storage.readAll();
    final sessions = <AssessmentSession>[];
    for (final entry in values.entries) {
      if (entry.key.startsWith(_prefix)) {
        final decoded = jsonDecode(entry.value);
        if (decoded is Map<String, dynamic>) {
          sessions.add(AssessmentSession.fromJson(decoded));
        }
      }
    }
    sessions.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return sessions;
  }
}

bool _validId(String value) =>
    RegExp(r'^[a-zA-Z0-9_-]{1,80}$').hasMatch(value);
