import 'dart:convert';

import 'package:flutter/services.dart';

enum QuestionDifficulty {
  mudah,
  sedang,
  sulit,
}

class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.subjectId,
    required this.subjectName,
    required this.category,
    required this.question,
    required this.options,
    required this.correctIndex,
    this.difficulty = QuestionDifficulty.sedang,
    this.explanation = '',
    this.hint = '',
    this.semester,
  });

  final String id;
  final String subjectId;
  final String subjectName;
  final String category;
  final String question;
  final List<String> options;
  final int correctIndex;
  final QuestionDifficulty difficulty;
  final String explanation;
  final String hint;
  final int? semester;

  String get correctOptionLetter {
    const List<String> letters = <String>['A', 'B', 'C', 'D', 'E'];
    if (correctIndex >= 0 && correctIndex < letters.length) {
      return letters[correctIndex];
    }
    return 'A';
  }

  String get difficultyLabel {
    switch (difficulty) {
      case QuestionDifficulty.mudah:
        return 'Mudah';
      case QuestionDifficulty.sedang:
        return 'Sedang';
      case QuestionDifficulty.sulit:
        return 'Sulit';
    }
  }

  factory QuizQuestion.fromJson(
    Map<String, dynamic> json, {
    String? subjectId,
    String? subjectName,
    String? category,
  }) {
    final String resolvedSubjectId = (subjectId ??
            json['kode_mk']?.toString() ??
            json['subjectId']?.toString() ??
            '')
        .trim();
    final String resolvedSubjectName = (subjectName ??
            json['nama_mk']?.toString() ??
            json['subjectName']?.toString() ??
            resolvedSubjectId)
        .trim();
    final String resolvedCategory = (category ??
            json['rumpun_ilmu']?.toString() ??
            json['category']?.toString() ??
            'Umum')
        .trim();

    final String rawDiff =
        (json['tingkat_kesulitan'] ?? json['difficulty'] ?? 'sedang')
            .toString()
            .toLowerCase()
            .trim();
    final QuestionDifficulty diff =
        (rawDiff == 'mudah' || rawDiff == 'dasar' || rawDiff == 'easy')
            ? QuestionDifficulty.mudah
            : ((rawDiff == 'sulit' || rawDiff == 'hots' || rawDiff == 'hard')
                ? QuestionDifficulty.sulit
                : QuestionDifficulty.sedang);

    final List<String> opts = _extractOptions(json);
    final int resolvedCorrectIndex = _extractCorrectIndex(json, opts);

    return QuizQuestion(
      id: (json['id_soal'] ?? json['id'] ?? '').toString().trim(),
      subjectId: resolvedSubjectId,
      subjectName: resolvedSubjectName,
      category: resolvedCategory,
      question: (json['pertanyaan'] ?? json['question'] ?? '').toString().trim(),
      options: opts,
      correctIndex: resolvedCorrectIndex,
      difficulty: diff,
      explanation:
          (json['pembahasan'] ?? json['explanation'] ?? '').toString().trim(),
      hint: (json['hint'] ?? '').toString().trim(),
      semester: (json['semester'] as num?)?.toInt(),
    );
  }

  static List<String> _extractOptions(Map<String, dynamic> json) {
    if (json['options'] is List) {
      return (json['options'] as List<dynamic>)
          .map((dynamic e) => e.toString())
          .toList(growable: false);
    }
    if (json['pilihan'] is List) {
      return (json['pilihan'] as List<dynamic>)
          .map((dynamic e) => e.toString())
          .toList(growable: false);
    }

    const List<String> keys = <String>[
      'opsi_a',
      'opsi_b',
      'opsi_c',
      'opsi_d',
      'opsi_e',
    ];
    final List<String> extracted = <String>[];
    for (final String key in keys) {
      final Object? val = json[key];
      if (val != null && val.toString().isNotEmpty) {
        extracted.add(val.toString());
      }
    }
    return List<String>.unmodifiable(extracted);
  }

  static int _extractCorrectIndex(
    Map<String, dynamic> json,
    List<String> options,
  ) {
    if (json['correctIndex'] is num) {
      return (json['correctIndex'] as num).toInt();
    }

    final Object? rawAnswer = json['jawaban_benar'] ?? json['jawaban'];
    if (rawAnswer is num) {
      return rawAnswer.toInt();
    }

    final String answerRaw = (rawAnswer ?? '').toString().trim();
    final String answerUpper = answerRaw.toUpperCase();
    const Map<String, int> letterToIndex = <String, int>{
      'A': 0,
      'B': 1,
      'C': 2,
      'D': 3,
      'E': 4,
    };

    if (letterToIndex.containsKey(answerUpper)) {
      return letterToIndex[answerUpper]!;
    }

    final int? parsedInt = int.tryParse(answerUpper);
    if (parsedInt != null && parsedInt >= 0 && parsedInt < options.length) {
      return parsedInt;
    }

    final int textMatch = options.indexWhere(
      (String opt) => opt.trim().toLowerCase() == answerRaw.toLowerCase(),
    );
    if (textMatch != -1) {
      return textMatch;
    }

    return 0;
  }
}

/// Ringkasan satu mata kuliah hasil pengelompokan dari bank soal JSON.
class SubjectInfo {
  const SubjectInfo({
    required this.id,
    required this.name,
    required this.category,
    required this.file,
    required this.questionCount,
  });

  final String id;
  final String name;
  final String category;
  final String file;
  final int questionCount;

  factory SubjectInfo.fromJson(Map<String, dynamic> json) {
    final String id = (json['kode_mk'] ?? json['id'] ?? '').toString().trim();
    return SubjectInfo(
      id: id,
      name: (json['nama_mk'] ?? json['name'] ?? id).toString().trim(),
      category:
          (json['rumpun_ilmu'] ?? json['category'] ?? 'Umum').toString().trim(),
      file: json['file']?.toString() ?? 'sobatti_bank_soal_lengkap.json',
      questionCount: (json['questionCount'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Memuat bank soal dari `assets/data/sobatti_bank_soal_lengkap.json` secara asinkron.
class QuestionJsonLoader {
  QuestionJsonLoader({AssetBundle? bundle}) : _bundle = bundle;

  static final QuestionJsonLoader instance = QuestionJsonLoader();

  static const String datasetPath = 'assets/data/sobatti_bank_soal_lengkap.json';
  static const String indexPath = datasetPath;

  final AssetBundle? _bundle;
  List<QuizQuestion> _allQuestions = const <QuizQuestion>[];
  List<SubjectInfo> _subjects = const <SubjectInfo>[];
  bool _loaded = false;

  AssetBundle get _assets => _bundle ?? rootBundle;

  bool get isReady => _loaded;

  List<QuizQuestion> get allQuestions =>
      List<QuizQuestion>.unmodifiable(_allQuestions);

  List<SubjectInfo> get subjects => List<SubjectInfo>.unmodifiable(_subjects);

  int get totalQuestions => _allQuestions.length;

  List<String> get categories {
    final Set<String> seen = <String>{};
    return _subjects
        .map((SubjectInfo s) => s.category)
        .where(seen.add)
        .toList(growable: false);
  }

  SubjectInfo? subjectById(String subjectId) {
    final String target = subjectId.trim().toUpperCase();
    for (final SubjectInfo info in _subjects) {
      if (info.id.trim().toUpperCase() == target) return info;
    }
    return null;
  }

  int questionCountOf(String subjectId) =>
      subjectById(subjectId)?.questionCount ?? 0;

  int questionCountInCategory(String category) => _subjects
      .where((SubjectInfo s) => s.category == category)
      .fold<int>(0, (int sum, SubjectInfo s) => sum + s.questionCount);

  Future<void> _ensureLoaded({bool forceReload = false}) async {
    if (_loaded && !forceReload) return;

    final String raw = await _assets.loadString(datasetPath);
    final List<QuizQuestion> parsed = parseBankSoalFile(raw);

    final Map<String, List<QuizQuestion>> grouped =
        <String, List<QuizQuestion>>{};
    for (final QuizQuestion q in parsed) {
      grouped.putIfAbsent(q.subjectId, () => <QuizQuestion>[]).add(q);
    }

    final List<SubjectInfo> builtSubjects = grouped.entries.map((entry) {
      final QuizQuestion sample = entry.value.first;
      return SubjectInfo(
        id: sample.subjectId,
        name: sample.subjectName,
        category: sample.category,
        file: 'sobatti_bank_soal_lengkap.json',
        questionCount: entry.value.length,
      );
    }).toList(growable: false);

    _allQuestions = List<QuizQuestion>.unmodifiable(parsed);
    _subjects = List<SubjectInfo>.unmodifiable(builtSubjects);
    _loaded = true;
  }

  Future<List<SubjectInfo>> loadSubjects({bool forceReload = false}) async {
    await _ensureLoaded(forceReload: forceReload);
    return subjects;
  }

  Future<List<QuizQuestion>> loadSubjectQuestions(String subjectId) async {
    await _ensureLoaded();
    final String target = subjectId.trim().toUpperCase();
    return _allQuestions
        .where((QuizQuestion q) => q.subjectId.trim().toUpperCase() == target)
        .toList(growable: false);
  }

  Future<List<QuizQuestion>> loadPool({
    String? subjectId,
    QuestionDifficulty? difficulty,
    String? category,
  }) async {
    await _ensureLoaded();
    final String? targetId = subjectId?.trim().toUpperCase();

    return _allQuestions.where((QuizQuestion q) {
      if (targetId != null &&
          q.subjectId.trim().toUpperCase() != targetId) {
        return false;
      }
      if (category != null && q.category != category) return false;
      if (difficulty != null && q.difficulty != difficulty) return false;
      return true;
    }).toList(growable: false);
  }

  static List<QuizQuestion> parseBankSoalFile(String raw) {
    final Object? decoded = jsonDecode(raw);
    List<dynamic> rawItems = const <dynamic>[];

    if (decoded is List<dynamic>) {
      rawItems = decoded;
    } else if (decoded is Map<String, dynamic>) {
      if (decoded['soal'] is List) {
        rawItems = decoded['soal'] as List<dynamic>;
      } else if (decoded['bank_soal'] is List) {
        rawItems = decoded['bank_soal'] as List<dynamic>;
      } else if (decoded['questions'] is List) {
        rawItems = decoded['questions'] as List<dynamic>;
      } else if (decoded['data'] is List) {
        rawItems = decoded['data'] as List<dynamic>;
      }
    }

    const Set<String> blockedSem7Codes = <String>{
      'SBT-LIT-701',
      'SBT-LIT-702',
      'SBT-LIT-703',
      'SBT-LIT-704',
    };
    return rawItems
        .map(
          (dynamic item) =>
              QuizQuestion.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .where((QuizQuestion q) =>
            q.semester != 7 &&
            !blockedSem7Codes.contains(q.subjectId.trim().toUpperCase()))
        .toList(growable: false);
  }

  static List<QuizQuestion> parseSubjectFile(String raw) =>
      parseBankSoalFile(raw);
}
