import 'dart:math';
import 'package:flutter/material.dart';
import '../data/datasources/question_json_loader.dart';
import '../models/app_models.dart';
import '../services/database_helper.dart';
import '../services/thesis_analytics_engine.dart';

class QuizProvider extends ChangeNotifier {
  List<QuestionModel> _allQuestions = [];
  List<QuizHistoryModel> _history = [];
  List<FsrsCardModel> _fsrsCards = [];
  List<QuizTelemetryModel> _telemetryLogs = [];
  bool _isSyncingJson = false;
  Future<void>? _ongoingLoad;

  List<QuestionModel> get allQuestions => _allQuestions;
  List<QuizHistoryModel> get history => _history;
  List<FsrsCardModel> get fsrsCards => _fsrsCards;
  List<QuizTelemetryModel> get telemetryLogs => _telemetryLogs;
  bool get isSyncingJson => _isSyncingJson;

  String _normalizeCode(String code) => code.trim().toUpperCase();

  String _dedupKey(String courseCode, String questionText) =>
      '${_normalizeCode(courseCode)}::${questionText.trim().toLowerCase()}';

  QuestionModel _mapJsonQuestionToModel(QuizQuestion item) {
    final List<String> opts = item.options;
    final String optA = opts.isNotEmpty ? opts[0] : '-';
    final String optB = opts.length > 1 ? opts[1] : '-';
    final String optC = opts.length > 2 ? opts[2] : '-';
    final String optD = opts.length > 3 ? opts[3] : '-';

    final String fullExplanation = item.hint.isNotEmpty
        ? '${item.explanation}\n\nHint: ${item.hint}'.trim()
        : item.explanation;

    return QuestionModel(
      courseCode: item.subjectId,
      questionType: 'multiple_choice',
      difficulty: item.difficultyLabel,
      questionText: item.question,
      codeBlock: '',
      optionA: optA,
      optionB: optB,
      optionC: optC,
      optionD: optD,
      correctOption: item.correctOptionLetter,
      explanation: fullExplanation,
      isPublished: 1,
    );
  }

  Future<List<QuestionModel>> _syncJsonBankIntoQuestions(
    List<QuestionModel> currentDbQuestions,
  ) async {
    try {
      final List<QuizQuestion> jsonItems =
          await QuestionJsonLoader.instance.loadPool();
      if (jsonItems.isEmpty) return currentDbQuestions;

      final Set<String> existingKeys = currentDbQuestions
          .map((QuestionModel q) => _dedupKey(q.courseCode, q.questionText))
          .toSet();

      final List<QuestionModel> missingModels = <QuestionModel>[];
      const Set<String> blockedSem7Codes = <String>{
        'SBT-LIT-701',
        'SBT-LIT-702',
        'SBT-LIT-703',
        'SBT-LIT-704',
      };
      for (final QuizQuestion item in jsonItems) {
        if (item.subjectId.isEmpty || item.question.isEmpty) continue;
        if (item.semester == 7 ||
            blockedSem7Codes.contains(_normalizeCode(item.subjectId))) {
          continue;
        }
        final String key = _dedupKey(item.subjectId, item.question);
        if (!existingKeys.contains(key)) {
          existingKeys.add(key);
          missingModels.add(_mapJsonQuestionToModel(item));
        }
      }

      if (missingModels.isEmpty) {
        return currentDbQuestions;
      }

      for (final QuestionModel model in missingModels) {
        try {
          await DatabaseHelper.instance.insertQuestion(model);
        } catch (_) {
          // Abaikan jika baris sudah ada di SQLite; tetap digabung di memori
        }
      }

      final List<QuestionModel> refreshed =
          await DatabaseHelper.instance.getAllQuestions(includeDrafts: false);
      if (refreshed.length >=
          currentDbQuestions.length + missingModels.length) {
        return refreshed;
      }

      return <QuestionModel>[...currentDbQuestions, ...missingModels];
    } catch (_) {
      return currentDbQuestions;
    }
  }

  /// Memastikan bank soal dari SQLite dan `assets/data/sobatti_bank_soal_lengkap.json`
  /// sudah dimuat sebelum kuis atau ujian dijalankan.
  Future<void> ensureQuestionsLoaded() async {
    if (_allQuestions.isNotEmpty) return;
    if (_ongoingLoad != null) {
      await _ongoingLoad;
      return;
    }
    await loadQuestionsAndHistory();
  }

  Future<void> loadQuestionsAndHistory({String userEmail = ''}) {
    if (_ongoingLoad != null && userEmail.isEmpty) {
      return _ongoingLoad!;
    }
    final Future<void> task =
        _performLoadQuestionsAndHistory(userEmail: userEmail);
    _ongoingLoad = task;
    return task;
  }

  Future<void> _performLoadQuestionsAndHistory({String userEmail = ''}) async {
    _isSyncingJson = true;
    try {
      final List<QuestionModel> dbQuestions =
          await DatabaseHelper.instance.getAllQuestions(includeDrafts: false);
      _allQuestions = await _syncJsonBankIntoQuestions(dbQuestions);

      if (userEmail.isNotEmpty) {
        _history = await DatabaseHelper.instance.getUserQuizHistory(userEmail);
        _fsrsCards = await DatabaseHelper.instance.getUserFsrsCards(userEmail);
        _telemetryLogs =
            await DatabaseHelper.instance.getUserQuizTelemetry(userEmail);
      }
    } finally {
      _isSyncingJson = false;
      _ongoingLoad = null;
      notifyListeners();
    }
  }

  List<QuestionModel> questionsForCourse(String courseCode) {
    final String target = _normalizeCode(courseCode);
    return _allQuestions
        .where((QuestionModel q) =>
            _normalizeCode(q.courseCode) == target && q.isPublished == 1)
        .toList();
  }

  List<QuestionModel> get10RandomizedQuestionsForCourse({
    required CourseModel course,
    required List<CourseModel> allCourses,
    int count = 10,
    int seedOffset = 0,
  }) {
    final Random rng =
        Random(DateTime.now().microsecondsSinceEpoch + seedOffset);
    final Set<String> seenTexts = <String>{};
    final List<QuestionModel> result = <QuestionModel>[];
    final String targetCode = _normalizeCode(course.courseCode);

    void addShuffledFrom(List<QuestionModel> source) {
      final List<QuestionModel> copy = List<QuestionModel>.from(source)
        ..shuffle(rng);
      for (final QuestionModel q in copy) {
        if (result.length >= count) break;
        final String key = q.questionText.trim().toLowerCase();
        if (!seenTexts.contains(key)) {
          seenTexts.add(key);
          result.add(q);
        }
      }
    }

    final List<QuestionModel> direct = _allQuestions
        .where((QuestionModel q) =>
            _normalizeCode(q.courseCode) == targetCode && q.isPublished == 1)
        .toList();
    addShuffledFrom(direct);

    if (result.length < count) {
      final Set<String> sameRumpunCodes = allCourses
          .where((CourseModel c) => c.rumpunIlmu == course.rumpunIlmu)
          .map((CourseModel c) => _normalizeCode(c.courseCode))
          .toSet();
      final List<QuestionModel> rumpunPool = _allQuestions
          .where((QuestionModel q) =>
              sameRumpunCodes.contains(_normalizeCode(q.courseCode)) &&
              q.isPublished == 1)
          .toList();
      addShuffledFrom(rumpunPool);
    }

    if (result.length < count) {
      final List<QuestionModel> globalPool =
          _allQuestions.where((QuestionModel q) => q.isPublished == 1).toList();
      addShuffledFrom(globalPool);
    }

    result.shuffle(rng);
    return result.take(count).toList();
  }

  List<QuestionModel> getFilteredMixedQuestions({
    required List<CourseModel> allCourses,
    int? semester,
    String? rumpunIlmu,
    int limit = 10,
  }) {
    final Set<String> allowedCodes = allCourses
        .where((CourseModel c) {
          final bool semOk =
              semester == null || semester == 0 || c.semester == semester;
          final bool rumpunOk = rumpunIlmu == null ||
              rumpunIlmu == 'Semua Rumpun' ||
              c.rumpunIlmu == rumpunIlmu;
          return semOk && rumpunOk;
        })
        .map((CourseModel c) => _normalizeCode(c.courseCode))
        .toSet();

    final List<QuestionModel> pool = _allQuestions
        .where((QuestionModel q) =>
            allowedCodes.contains(_normalizeCode(q.courseCode)) &&
            q.isPublished == 1)
        .toList();
    pool.shuffle();
    return pool.take(limit).toList();
  }

  Future<void> saveQuizAttempt(QuizHistoryModel attempt) async {
    await DatabaseHelper.instance.insertQuizHistory(attempt);
    _history =
        await DatabaseHelper.instance.getUserQuizHistory(attempt.userEmail);
    notifyListeners();
  }

  Future<void> recordPsychometricSession({
    required String userEmail,
    required String courseCode,
    required String quizTitle,
    required List<QuestionModel> questions,
    required List<bool> correctnessList,
    required List<String> confidenceList,
    required QuizTelemetryModel telemetry,
  }) async {
    await DatabaseHelper.instance.insertQuizTelemetry(telemetry);

    final Map<String, FsrsCardModel> existingMap = <String, FsrsCardModel>{
      for (final FsrsCardModel card in _fsrsCards)
        card.questionText.trim().toLowerCase(): card,
    };

    final String nowIso = DateTime.now().toIso8601String();
    for (int i = 0; i < questions.length; i++) {
      final QuestionModel q = questions[i];
      final bool isCorrect =
          i < correctnessList.length ? correctnessList[i] : false;
      final String conf =
          i < confidenceList.length ? confidenceList[i] : 'Yakin';
      final String key = q.questionText.trim().toLowerCase();
      final FsrsCardModel? prev = existingMap[key];

      if (!isCorrect || prev != null) {
        final sched = ThesisAnalyticsEngine.updateFsrsSchedule(
          currentStability: prev?.stabilityDays ?? 1.0,
          currentDifficulty: prev?.difficulty ?? 0.55,
          isCorrect: isCorrect,
          confidence: conf,
        );
        await DatabaseHelper.instance.upsertFsrsCard(
          FsrsCardModel(
            userEmail: userEmail,
            questionText: q.questionText,
            courseCode: q.courseCode,
            stabilityDays: sched.stability,
            difficulty: sched.difficulty,
            reps: (prev?.reps ?? 0) + 1,
            lapses: (prev?.lapses ?? 0) + (isCorrect ? 0 : 1),
            lastReviewAt: nowIso,
            nextReviewAt: sched.nextReview.toIso8601String(),
            lastConfidence: conf,
          ),
        );
      }
    }

    _fsrsCards = await DatabaseHelper.instance.getUserFsrsCards(userEmail);
    _telemetryLogs =
        await DatabaseHelper.instance.getUserQuizTelemetry(userEmail);
    notifyListeners();
  }

  List<QuestionModel> getDueFsrsQuestions({int limit = 10}) {
    final DateTime now = DateTime.now();
    final Map<String, QuestionModel> byText = <String, QuestionModel>{
      for (final QuestionModel q in _allQuestions)
        q.questionText.trim().toLowerCase(): q,
    };

    final List<QuestionModel> due = <QuestionModel>[];
    final List<QuestionModel> fallback = <QuestionModel>[];

    for (final FsrsCardModel card in _fsrsCards) {
      final QuestionModel? q = byText[card.questionText.trim().toLowerCase()];
      if (q == null) continue;
      final DateTime? nextDt = DateTime.tryParse(card.nextReviewAt);
      final double retrievability = ThesisAnalyticsEngine.computeRetrievability(
        stabilityDays: card.stabilityDays,
        lastReviewIso: card.lastReviewAt,
      );
      if ((nextDt != null && !nextDt.isAfter(now)) || retrievability < 0.90) {
        due.add(q);
      } else {
        fallback.add(q);
      }
    }

    final List<QuestionModel> combined = <QuestionModel>[...due, ...fallback];
    return combined.take(limit).toList();
  }

  Map<String, double> get bktMasteryByCourse {
    final Map<String, List<int>> scoresByCourse = <String, List<int>>{};
    for (final QuizHistoryModel h in _history.reversed) {
      if (h.courseCode.isEmpty ||
          h.courseCode == 'MIXED' ||
          h.courseCode == 'SOBATTI-QUIZ' ||
          h.courseCode == 'FSRS-REMEDIAL') {
        continue;
      }
      scoresByCourse.putIfAbsent(h.courseCode, () => <int>[]).add(h.score);
    }

    final Map<String, double> mastery = <String, double>{};
    for (final MapEntry<String, List<int>> entry in scoresByCourse.entries) {
      mastery[entry.key] =
          ThesisAnalyticsEngine.computeBktMasteryFromScores(entry.value);
    }
    return mastery;
  }

  Future<void> addCustomQuestions(List<QuestionModel> items) async {
    for (final QuestionModel q in items) {
      await DatabaseHelper.instance.insertQuestion(q);
    }
    final List<QuestionModel> dbQuestions =
        await DatabaseHelper.instance.getAllQuestions(includeDrafts: false);
    _allQuestions = await _syncJsonBankIntoQuestions(dbQuestions);
    notifyListeners();
  }

  int get averageScore {
    if (_history.isEmpty) return 0;
    final int sum =
        _history.fold<int>(0, (int acc, QuizHistoryModel h) => acc + h.score);
    return (sum / _history.length).round();
  }

  int bestScoreForCourse(String courseCode) {
    final String target = _normalizeCode(courseCode);
    final Iterable<QuizHistoryModel> matches = _history
        .where((QuizHistoryModel h) => _normalizeCode(h.courseCode) == target);
    if (matches.isEmpty) return 0;
    return matches
        .map((QuizHistoryModel e) => e.score)
        .reduce((int a, int b) => a > b ? a : b);
  }
}
