import 'dart:math';
import 'package:sqflite/sqflite.dart';
import '../models/quiz_models.dart';

mixin CourseQuizDatabaseMixin {
  Future<Database> get database;

  Future<void> ensureQuizTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS course_quiz_rules (
        course_code TEXT PRIMARY KEY,
        question_count INTEGER NOT NULL DEFAULT 10,
        quota_dasar INTEGER NOT NULL DEFAULT 4,
        quota_menengah INTEGER NOT NULL DEFAULT 4,
        quota_hots INTEGER NOT NULL DEFAULT 2,
        weight_dasar INTEGER NOT NULL DEFAULT 10,
        weight_menengah INTEGER NOT NULL DEFAULT 15,
        weight_hots INTEGER NOT NULL DEFAULT 25,
        duration_seconds INTEGER NOT NULL DEFAULT 900,
        passing_score INTEGER NOT NULL DEFAULT 75,
        avoid_repeat INTEGER NOT NULL DEFAULT 1,
        shuffle_options INTEGER NOT NULL DEFAULT 1,
        max_attempts_per_day INTEGER NOT NULL DEFAULT 5,
        allow_mode_switch INTEGER NOT NULL DEFAULT 1,
        default_mode TEXT NOT NULL DEFAULT 'practice'
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS course_question_progress (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_email TEXT NOT NULL,
        course_code TEXT NOT NULL,
        question_id TEXT NOT NULL,
        is_mastered INTEGER NOT NULL DEFAULT 0,
        wrong_count INTEGER NOT NULL DEFAULT 0,
        updated_at TEXT NOT NULL,
        UNIQUE(user_email, course_code, question_id)
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS course_quiz_attempts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_email TEXT NOT NULL,
        course_code TEXT NOT NULL,
        mode TEXT NOT NULL,
        score REAL NOT NULL,
        correct_count INTEGER NOT NULL,
        total_questions INTEGER NOT NULL,
        duration_used_seconds INTEGER NOT NULL DEFAULT 0,
        passed INTEGER NOT NULL DEFAULT 0,
        attempt_date TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
  }

  Future<CourseQuizRule> getCourseQuizRule(String courseCode) async {
    final db = await database;
    await ensureQuizTables(db);
    final cleanCode = courseCode.trim().toUpperCase();

    final rows = await db.query(
      'course_quiz_rules',
      where: 'UPPER(course_code) = ?',
      whereArgs: [cleanCode],
      limit: 1,
    );

    if (rows.isEmpty) {
      return CourseQuizRule.defaultFor(cleanCode);
    }
    return CourseQuizRule.fromMap(rows.first);
  }

  Future<void> saveCourseQuizRule(CourseQuizRule rule) async {
    final db = await database;
    await ensureQuizTables(db);
    await db.insert(
      'course_quiz_rules',
      rule.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Map<String, dynamic>> getCourseMasteryStats({
    required String userEmail,
    required String courseCode,
  }) async {
    final db = await database;
    await ensureQuizTables(db);
    final cleanCode = courseCode.trim().toUpperCase();
    final cleanEmail = userEmail.trim().toLowerCase();

    final totalCount = Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT COUNT(*) FROM questions WHERE UPPER(course_code) = ? AND is_published = 1',
            [cleanCode],
          ),
        ) ??
        0;

    final masteredCount = Sqflite.firstIntValue(
          await db.rawQuery(
            '''
            SELECT COUNT(*) FROM course_question_progress
            WHERE LOWER(user_email) = ? AND UPPER(course_code) = ? AND is_mastered = 1
            ''',
            [cleanEmail, cleanCode],
          ),
        ) ??
        0;

    return {
      'total': totalCount,
      'mastered': masteredCount > totalCount ? totalCount : masteredCount,
    };
  }

  Future<int> getTodayAttemptCount({
    required String userEmail,
    required String courseCode,
  }) async {
    final db = await database;
    await ensureQuizTables(db);
    final cleanCode = courseCode.trim().toUpperCase();
    final cleanEmail = userEmail.trim().toLowerCase();
    final todayPrefix = DateTime.now().toIso8601String().substring(0, 10);

    return Sqflite.firstIntValue(
          await db.rawQuery(
            '''
            SELECT COUNT(*) FROM course_quiz_attempts
            WHERE LOWER(user_email) = ? AND UPPER(course_code) = ? AND attempt_date = ?
            ''',
            [cleanEmail, cleanCode, todayPrefix],
          ),
        ) ??
        0;
  }

  Future<void> resetCourseQuestionHistory({
    required String userEmail,
    required String courseCode,
  }) async {
    final db = await database;
    await ensureQuizTables(db);
    await db.delete(
      'course_question_progress',
      where: 'LOWER(user_email) = ? AND UPPER(course_code) = ?',
      whereArgs: [
        userEmail.trim().toLowerCase(),
        courseCode.trim().toUpperCase(),
      ],
    );
  }

  Future<CourseQuizSession> startCourseQuizSession({
    required String courseCode,
    required String userEmail,
    String? overrideMode,
  }) async {
    final db = await database;
    await ensureQuizTables(db);
    final cleanCode = courseCode.trim().toUpperCase();
    final cleanEmail = userEmail.trim().toLowerCase();

    final rule = await getCourseQuizRule(cleanCode);

    if (rule.maxAttemptsPerDay > 0) {
      final todayAttempts = await getTodayAttemptCount(
        userEmail: cleanEmail,
        courseCode: cleanCode,
      );
      if (todayAttempts >= rule.maxAttemptsPerDay) {
        throw StateError(
          'Kuota percobaan harian (${rule.maxAttemptsPerDay}x) untuk mata kuliah ini sudah habis.',
        );
      }
    }

    final rawRows = await db.query(
      'questions',
      where: 'UPPER(course_code) = ? AND is_published = 1',
      whereArgs: [cleanCode],
    );

    if (rawRows.isEmpty) {
      return CourseQuizSession(
        courseCode: cleanCode,
        mode: overrideMode ?? rule.defaultMode,
        rule: rule,
        questions: const [],
      );
    }

    final masteredRows = await db.query(
      'course_question_progress',
      columns: ['question_id'],
      where:
          'LOWER(user_email) = ? AND UPPER(course_code) = ? AND is_mastered = 1',
      whereArgs: [cleanEmail, cleanCode],
    );
    final masteredIds =
        masteredRows.map((e) => (e['question_id'] ?? '').toString()).toSet();

    final rng = Random();

    QuizQuestion mapRowToQuestion(Map<String, dynamic> row) {
      final rawCorrect =
          (row['correct_option'] ?? 'A').toString().trim().toUpperCase();
      final rawEntries = <MapEntry<String, String>>[
        MapEntry('A', (row['option_a'] ?? '').toString()),
        MapEntry('B', (row['option_b'] ?? '').toString()),
        MapEntry('C', (row['option_c'] ?? '').toString()),
        MapEntry('D', (row['option_d'] ?? '').toString()),
      ];

      if (rule.shuffleOptions) {
        rawEntries.shuffle(rng);
      }

      const letters = ['A', 'B', 'C', 'D'];
      String mappedCorrectKey = 'A';
      final options = <QuizOption>[];

      for (int i = 0; i < rawEntries.length; i++) {
        final isRight = rawEntries[i].key == rawCorrect;
        if (isRight) mappedCorrectKey = letters[i];
        options.add(
          QuizOption(
            key: letters[i],
            text: rawEntries[i].value,
            isCorrect: isRight,
          ),
        );
      }

      return QuizQuestion(
        id: (row['id'] ?? '').toString(),
        courseCode: cleanCode,
        difficulty:
            QuizDifficulty.fromString((row['difficulty'] ?? 'Dasar').toString()),
        questionText: (row['question_text'] ?? '').toString(),
        codeBlock: (row['code_block'] ?? '').toString(),
        options: options,
        correctOptionKey: mappedCorrectKey,
        explanation: (row['explanation'] ?? '').toString(),
      );
    }

    final allQuestions = rawRows.map(mapRowToQuestion).toList();

    List<QuizQuestion> pickByDifficulty(
      QuizDifficulty diff,
      int targetCount,
    ) {
      if (targetCount <= 0) return [];
      final pool = allQuestions.where((q) => q.difficulty == diff).toList()
        ..shuffle(rng);

      if (!rule.avoidRepeat) {
        return pool.take(targetCount).toList();
      }

      final unmastered =
          pool.where((q) => !masteredIds.contains(q.id)).toList();
      final mastered = pool.where((q) => masteredIds.contains(q.id)).toList();
      return <QuizQuestion>[...unmastered, ...mastered]
          .take(targetCount)
          .toList();
    }

    final selected = <QuizQuestion>[
      ...pickByDifficulty(QuizDifficulty.dasar, rule.quotaDasar),
      ...pickByDifficulty(QuizDifficulty.menengah, rule.quotaMenengah),
      ...pickByDifficulty(QuizDifficulty.hots, rule.quotaHots),
    ];

    if (selected.length < rule.questionCount) {
      final selectedIds = selected.map((e) => e.id).toSet();
      final remainder = allQuestions
          .where((q) => !selectedIds.contains(q.id))
          .toList()
        ..shuffle(rng);
      if (rule.avoidRepeat) {
        remainder.sort((a, b) {
          final aM = masteredIds.contains(a.id) ? 1 : 0;
          final bM = masteredIds.contains(b.id) ? 1 : 0;
          return aM.compareTo(bM);
        });
      }
      selected.addAll(remainder.take(rule.questionCount - selected.length));
    }

    selected.shuffle(rng);

    final effectiveMode = rule.allowModeSwitch
        ? (overrideMode ?? rule.defaultMode)
        : rule.defaultMode;

    return CourseQuizSession(
      courseCode: cleanCode,
      mode: effectiveMode,
      rule: rule,
      questions: selected,
    );
  }

  Future<void> submitCourseQuizResult({
    required String userEmail,
    required String courseCode,
    required String mode,
    required double score,
    required int correctCount,
    required int totalQuestions,
    required int durationUsedSeconds,
    required bool passed,
    required List<String> masteredQuestionIds,
    List<String> wrongQuestionIds = const [],
  }) async {
    final db = await database;
    await ensureQuizTables(db);
    final cleanEmail = userEmail.trim().toLowerCase();
    final cleanCode = courseCode.trim().toUpperCase();
    final nowIso = DateTime.now().toIso8601String();
    final today = nowIso.substring(0, 10);

    await db.transaction((txn) async {
      await txn.insert('course_quiz_attempts', {
        'user_email': cleanEmail,
        'course_code': cleanCode,
        'mode': mode,
        'score': score,
        'correct_count': correctCount,
        'total_questions': totalQuestions,
        'duration_used_seconds': durationUsedSeconds,
        'passed': passed ? 1 : 0,
        'attempt_date': today,
        'created_at': nowIso,
      });

      for (final qId in masteredQuestionIds) {
        await txn.insert(
          'course_question_progress',
          {
            'user_email': cleanEmail,
            'course_code': cleanCode,
            'question_id': qId,
            'is_mastered': 1,
            'wrong_count': 0,
            'updated_at': nowIso,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      for (final qId in wrongQuestionIds) {
        await txn.rawInsert('''
          INSERT INTO course_question_progress (
            user_email, course_code, question_id, is_mastered, wrong_count, updated_at
          ) VALUES (?, ?, ?, 0, 1, ?)
          ON CONFLICT(user_email, course_code, question_id)
          DO UPDATE SET wrong_count = wrong_count + 1, updated_at = excluded.updated_at
        ''', [cleanEmail, cleanCode, qId, nowIso]);
      }
    });
  }
}