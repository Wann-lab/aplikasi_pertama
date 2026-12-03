import 'dart:math';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/app_models.dart';
import '../models/quiz_models.dart';
import 'seed_data.dart';

class DatabaseHelper {
  DatabaseHelper._init();
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;
  static const int _dbVersion = 4;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('sobatti_learning_v4.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);
    return await openDatabase(
      path,
      version: _dbVersion,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
      onOpen: (db) async {
        await _createCourseQuizTables(db);
        await _seedFromSeedData(db);
      },
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        student_level TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS admins (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        access_code TEXT NOT NULL,
        title TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS courses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        course_code TEXT NOT NULL UNIQUE,
        course_name TEXT NOT NULL,
        semester INTEGER NOT NULL,
        rumpun_ilmu TEXT NOT NULL,
        description TEXT NOT NULL,
        youtube_url TEXT NOT NULL DEFAULT ''
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS modules (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        course_code TEXT NOT NULL,
        title TEXT NOT NULL,
        summary TEXT NOT NULL,
        analogy TEXT NOT NULL,
        content_body TEXT NOT NULL,
        code_snippet TEXT NOT NULL DEFAULT '',
        code_language TEXT NOT NULL DEFAULT 'dart',
        difficulty TEXT NOT NULL DEFAULT 'Dasar',
        estimated_minutes INTEGER NOT NULL DEFAULT 15,
        youtube_url TEXT NOT NULL DEFAULT ''
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS questions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        course_code TEXT NOT NULL,
        question_type TEXT NOT NULL DEFAULT 'multiple_choice',
        difficulty TEXT NOT NULL DEFAULT 'Dasar',
        question_text TEXT NOT NULL,
        code_block TEXT NOT NULL DEFAULT '',
        option_a TEXT NOT NULL,
        option_b TEXT NOT NULL,
        option_c TEXT NOT NULL,
        option_d TEXT NOT NULL,
        correct_option TEXT NOT NULL,
        explanation TEXT NOT NULL DEFAULT '',
        is_published INTEGER NOT NULL DEFAULT 1
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS classes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        class_code TEXT NOT NULL UNIQUE,
        class_name TEXT NOT NULL,
        course_code TEXT NOT NULL,
        lecturer_name TEXT NOT NULL,
        description TEXT NOT NULL DEFAULT ''
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS class_members (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        class_code TEXT NOT NULL,
        user_email TEXT NOT NULL,
        user_name TEXT NOT NULL,
        latest_score INTEGER NOT NULL DEFAULT 0,
        joined_at TEXT NOT NULL DEFAULT '',
        UNIQUE(class_code, user_email)
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS learning_packages (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        package_code TEXT NOT NULL UNIQUE,
        title TEXT NOT NULL,
        subtitle TEXT NOT NULL,
        tier TEXT NOT NULL,
        price_label TEXT NOT NULL,
        course_codes_csv TEXT NOT NULL,
        badge_color_hex TEXT NOT NULL DEFAULT '0F203E'
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS package_vouchers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        voucher_code TEXT NOT NULL UNIQUE,
        package_code TEXT NOT NULL,
        is_used INTEGER NOT NULL DEFAULT 0,
        used_by_email TEXT NOT NULL DEFAULT ''
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS quiz_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_email TEXT NOT NULL,
        quiz_title TEXT NOT NULL,
        course_code TEXT NOT NULL,
        score INTEGER NOT NULL,
        correct_count INTEGER NOT NULL,
        total_questions INTEGER NOT NULL,
        mode TEXT NOT NULL,
        completed_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS fsrs_cards (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_email TEXT NOT NULL,
        question_text TEXT NOT NULL,
        course_code TEXT NOT NULL,
        stability_days REAL NOT NULL,
        difficulty REAL NOT NULL,
        reps INTEGER NOT NULL,
        lapses INTEGER NOT NULL,
        last_review_at TEXT NOT NULL,
        next_review_at TEXT NOT NULL,
        last_confidence TEXT NOT NULL DEFAULT 'Yakin',
        UNIQUE(user_email, question_text)
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS quiz_telemetry (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_email TEXT NOT NULL,
        course_code TEXT NOT NULL,
        quiz_title TEXT NOT NULL,
        irt_theta REAL NOT NULL,
        irt_score INTEGER NOT NULL,
        brier_score REAL NOT NULL,
        calibration_pct REAL NOT NULL,
        misconception_count INTEGER NOT NULL,
        rapid_guess_count INTEGER NOT NULL,
        median_rt_ms INTEGER NOT NULL,
        is_adaptive INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS ui_showcase_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        widget_key TEXT NOT NULL UNIQUE,
        title TEXT NOT NULL,
        category TEXT NOT NULL,
        description TEXT NOT NULL,
        code_snippet TEXT NOT NULL,
        linked_courses_csv TEXT NOT NULL DEFAULT '',
        is_enabled INTEGER NOT NULL DEFAULT 1
      )
    ''');

    await _createCourseQuizTables(db);
    await _seedInitialData(db);
  }

  Future<void> _createCourseQuizTables(Database db) async {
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
        duration_used_seconds INTEGER NOT NULL,
        passed INTEGER NOT NULL DEFAULT 0,
        attempt_date TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
  }

  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    await _createDB(db, newVersion);
  }

  Future<void> _seedInitialData(Database db) async {
    await db.insert(
      'admins',
      {
        'name': 'Administrator SobatTI',
        'email': 'admin@sobatti.id',
        'access_code': 'ADMIN2026',
        'title': 'Lead Platform & Content Director',
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );

    await db.insert(
      'users',
      {
        'name': 'Mahasiswa SobatTI',
        'email': 'mahasiswa@ranah.id',
        'password': '123456',
        'student_level': 'Mahasiswa Aktif TI',
        'created_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );

    final initialPackages = [
      {
        'package_code': 'PKG-FUND-12',
        'title': 'Paket Fundamental Semester 1-2',
        'subtitle': 'Algoritma, Struktur Data & Basis Data',
        'tier': 'Gratis',
        'price_label': 'Gratis',
        'course_codes_csv': 'SBT-ALG-101,SBT-ALG-102,SBT-SYS-201,SBT-RPL-201',
        'badge_color_hex': '15803D',
      },
      {
        'package_code': 'PKG-FULLSTACK',
        'title': 'Paket Fullstack Mobile & Web',
        'subtitle': 'Flutter, Pemrograman Web & REST API',
        'tier': 'Pro',
        'price_label': 'Voucher Pro',
        'course_codes_csv': 'SBT-RPL-402,SBT-RPL-503,SBT-RPL-601',
        'badge_color_hex': '0F203E',
      },
      {
        'package_code': 'PKG-DS-AI',
        'title': 'Paket Data Science & AI',
        'subtitle': 'Machine Learning, Deep Learning & Big Data',
        'tier': 'Pro',
        'price_label': 'Voucher Pro',
        'course_codes_csv': 'SBT-SYS-402,SBT-MTK-501,SBT-SYS-601',
        'badge_color_hex': '0F203E',
      },
    ];
    for (final pkg in initialPackages) {
      await db.insert('learning_packages', pkg,
          conflictAlgorithm: ConflictAlgorithm.ignore);
    }

    await db.insert(
      'package_vouchers',
      {
        'voucher_code': 'PRO-SOBATTI26',
        'package_code': 'PKG-FULLSTACK',
        'is_used': 0,
        'used_by_email': '',
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );

    final initialCourses = [
      {
        'course_code': 'SBT-ALG-101',
        'course_name': 'Algoritma & Pemrograman Dasar',
        'semester': 1,
        'rumpun_ilmu': 'Pemrograman & Algoritma',
        'description':
            'Fondasi logika pemrograman terstruktur, percabangan, perulangan, dan fungsi.',
        'youtube_url': '',
      },
      {
        'course_code': 'SBT-ALG-102',
        'course_name': 'Struktur Data & Kompleksitas',
        'semester': 2,
        'rumpun_ilmu': 'Pemrograman & Algoritma',
        'description':
            'Array, Linked List, Stack, Queue, Tree, Graph, dan analisis Big-O.',
        'youtube_url': '',
      },
      {
        'course_code': 'SBT-SYS-201',
        'course_name': 'Sistem Basis Data Relasional',
        'semester': 2,
        'rumpun_ilmu': 'Sistem & Basis Data',
        'description':
            'Perancangan ERD, normalisasi tabel, serta query SQL lanjutan.',
        'youtube_url': '',
      },
      {
        'course_code': 'SBT-RPL-402',
        'course_name': 'Pemrograman Mobile Flutter',
        'semester': 4,
        'rumpun_ilmu': 'Rekayasa Perangkat Lunak',
        'description':
            'Pengembangan aplikasi lintas platform menggunakan Flutter, State Management, dan SQLite.',
        'youtube_url': '',
      },
    ];
    for (final c in initialCourses) {
      await db.insert('courses', c, conflictAlgorithm: ConflictAlgorithm.ignore);
    }

    final showcaseItems = [
      {
        'widget_key': 'pulse_button',
        'title': 'Magnetic Pulse CTA',
        'category': 'Implicit Animation',
        'description':
            'Tombol taktil dengan efek skala elastis saat ditekan menggunakan AnimatedScale.',
        'code_snippet':
            'AnimatedScale(\n  scale: _pressed ? 0.94 : 1.0,\n  duration: const Duration(milliseconds: 140),\n  child: child,\n)',
        'linked_courses_csv': 'SBT-RPL-402',
        'is_enabled': 1,
      },
      {
        'widget_key': 'flip_card',
        'title': '3D Perspective Flip Card',
        'category': 'Matrix4 Transform',
        'description':
            'Kartu flashcard interaktif 3D berbasis AnimationController dan Matrix4.rotationY.',
        'code_snippet':
            'Transform(\n  alignment: Alignment.center,\n  transform: Matrix4.identity()..setEntry(3, 2, 0.001)..rotateY(angle),\n  child: child,\n)',
        'linked_courses_csv': 'SBT-RPL-402',
        'is_enabled': 1,
      },
      {
        'widget_key': 'liquid_progress',
        'title': 'Smooth Mastery Bar',
        'category': 'TweenAnimationBuilder',
        'description':
            'Indikator progres penguasaan materi yang bertransisi halus 60fps.',
        'code_snippet':
            'TweenAnimationBuilder<double>(\n  tween: Tween(begin: 0, end: progress),\n  duration: const Duration(milliseconds: 650),\n  builder: (_, val, __) => LinearProgressIndicator(value: val),\n)',
        'linked_courses_csv': 'SBT-RPL-402',
        'is_enabled': 1,
      },
      {
        'widget_key': 'shake_feedback',
        'title': 'Error Shake Feedback',
        'category': 'Physics Curve',
        'description':
            'Umpan balik getaran horizontal saat validasi input gagal atau jawaban keliru.',
        'code_snippet':
            'Transform.translate(\n  offset: Offset(sin(controller.value * pi * 6) * 8, 0),\n  child: child,\n)',
        'linked_courses_csv': 'SBT-RPL-402',
        'is_enabled': 1,
      },
      {
        'widget_key': 'morph_toggle',
        'title': 'Morphing Status Pill',
        'category': 'AnimatedContainer',
        'description':
            'Transisi bentuk, warna, dan bayangan kontainer secara otomatis.',
        'code_snippet':
            'AnimatedContainer(\n  duration: const Duration(milliseconds: 260),\n  curve: Curves.easeOutCubic,\n  decoration: BoxDecoration(...),\n)',
        'linked_courses_csv': 'SBT-RPL-402',
        'is_enabled': 1,
      },
      {
        'widget_key': 'ripple_badge',
        'title': 'Live Radar Pulse Badge',
        'category': 'Repeating Controller',
        'description':
            'Lencana indikator sesi aktif dengan gelombang radar berulang.',
        'code_snippet':
            'ScaleTransition(\n  scale: Tween(begin: 0.9, end: 1.25).animate(controller),\n  child: badge,\n)',
        'linked_courses_csv': 'SBT-RPL-402',
        'is_enabled': 1,
      },
      {
        'widget_key': 'swipe_stack',
        'title': 'Gesture Drag Card',
        'category': 'GestureDetector + Spring',
        'description':
            'Kartu interaktif yang mengikuti gestur geser jari dan kembali ke posisi semula.',
        'code_snippet':
            'GestureDetector(\n  onPanUpdate: (d) => setState(() => offset += d.delta),\n  onPanEnd: (_) => setState(() => offset = Offset.zero),\n)',
        'linked_courses_csv': 'SBT-RPL-402',
        'is_enabled': 1,
      },
    ];
    for (final item in showcaseItems) {
      await db.insert('ui_showcase_items', item,
          conflictAlgorithm: ConflictAlgorithm.ignore);
    }

    await _seedFromSeedData(db);
  }

  Future<void> _seedFromSeedData(Database db) async {
    for (final course in SeedData.getCourses()) {
      await db.insert(
        'courses',
        {
          'course_code': course['course_code'],
          'course_name': course['course_name'],
          'semester': course['semester'],
          'rumpun_ilmu': course['rumpun_ilmu'],
          'description': course['description'],
          'youtube_url': course['youtube_url'] ?? '',
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }

    for (final pkg in SeedData.getLearningPackages()) {
      await db.insert(
        'learning_packages',
        pkg,
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }

    for (final v in SeedData.getVouchers()) {
      await db.insert(
        'package_vouchers',
        {
          'voucher_code': v['voucher_code'],
          'package_code': v['package_code'],
          'is_used': v['is_redeemed'] ?? 0,
          'used_by_email': v['redeemed_by_email'] ?? '',
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }

    for (final rule in SeedData.getCourseQuizRules()) {
      await db.insert(
        'course_quiz_rules',
        rule,
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }

    final moduleCount = Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM modules'),
        ) ??
        0;
    if (moduleCount == 0) {
      for (final mod in SeedData.getModules()) {
        await db.insert(
          'modules',
          {
            'course_code': mod['course_code'],
            'title': mod['title'],
            'summary': mod['summary'],
            'analogy': mod['analogy'],
            'content_body': mod['content_body'],
            'code_snippet': mod['code_snippet'] ?? '',
            'code_language': mod['code_language'] ?? 'dart',
            'difficulty': mod['difficulty'] ?? 'Dasar',
            'estimated_minutes': mod['estimated_minutes'] ?? 15,
            'youtube_url': mod['youtube_url'] ?? '',
          },
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }
    }

    final questionCount = Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM questions'),
        ) ??
        0;
    if (questionCount == 0) {
      for (final q in SeedData.getQuestions()) {
        await db.insert(
          'questions',
          q,
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }
    }
  }

  // ===========================================================================
  // MAPPERS UNTUK APP_MODELS.DART
  // ===========================================================================

  UserModel _userFromRow(Map<String, dynamic> r) => UserModel(
        id: (r['id'] as num?)?.toInt(),
        name: (r['name'] ?? '').toString(),
        email: (r['email'] ?? '').toString(),
        password: (r['password'] ?? '').toString(),
        studentLevel: (r['student_level'] ?? 'Mahasiswa TI').toString(),
        createdAt: (r['created_at'] ?? '').toString(),
      );

  CourseModel _courseFromRow(Map<String, dynamic> r) => CourseModel(
        id: (r['id'] as num?)?.toInt(),
        courseCode: (r['course_code'] ?? '').toString(),
        courseName: (r['course_name'] ?? '').toString(),
        semester: (r['semester'] as num?)?.toInt() ?? 1,
        rumpunIlmu: (r['rumpun_ilmu'] ?? '').toString(),
        description: (r['description'] ?? '').toString(),
        youtubeUrl: (r['youtube_url'] ?? '').toString(),
      );

  ModuleModel _moduleFromRow(Map<String, dynamic> r) => ModuleModel(
        id: (r['id'] as num?)?.toInt(),
        courseCode: (r['course_code'] ?? '').toString(),
        title: (r['title'] ?? '').toString(),
        summary: (r['summary'] ?? '').toString(),
        analogy: (r['analogy'] ?? '').toString(),
        contentBody: (r['content_body'] ?? '').toString(),
        codeSnippet: (r['code_snippet'] ?? '').toString(),
        codeLanguage: (r['code_language'] ?? 'dart').toString(),
        difficulty: (r['difficulty'] ?? 'Dasar').toString(),
        estimatedMinutes: (r['estimated_minutes'] as num?)?.toInt() ?? 15,
        youtubeUrl: (r['youtube_url'] ?? '').toString(),
      );

  QuestionModel _questionFromRow(Map<String, dynamic> r) => QuestionModel(
        id: (r['id'] as num?)?.toInt(),
        courseCode: (r['course_code'] ?? '').toString(),
        questionType: (r['question_type'] ?? 'multiple_choice').toString(),
        difficulty: (r['difficulty'] ?? 'Dasar').toString(),
        questionText: (r['question_text'] ?? '').toString(),
        codeBlock: (r['code_block'] ?? '').toString(),
        optionA: (r['option_a'] ?? '').toString(),
        optionB: (r['option_b'] ?? '').toString(),
        optionC: (r['option_c'] ?? '').toString(),
        optionD: (r['option_d'] ?? '').toString(),
        correctOption: (r['correct_option'] ?? 'A').toString(),
        explanation: (r['explanation'] ?? '').toString(),
        isPublished: (r['is_published'] as num?)?.toInt() ?? 1,
      );

  ClassModel _classFromRow(Map<String, dynamic> r) => ClassModel(
        id: (r['id'] as num?)?.toInt(),
        classCode: (r['class_code'] ?? '').toString(),
        className: (r['class_name'] ?? '').toString(),
        courseCode: (r['course_code'] ?? '').toString(),
        lecturerName: (r['lecturer_name'] ?? '').toString(),
        description: (r['description'] ?? '').toString(),
      );

  LearningPackageModel _packageFromRow(Map<String, dynamic> r) =>
      LearningPackageModel(
        id: (r['id'] as num?)?.toInt(),
        packageCode: (r['package_code'] ?? '').toString(),
        title: (r['title'] ?? '').toString(),
        subtitle: (r['subtitle'] ?? '').toString(),
        tier: (r['tier'] ?? 'Gratis').toString(),
        priceLabel: (r['price_label'] ?? 'Gratis').toString(),
        courseCodesCsv: (r['course_codes_csv'] ?? '').toString(),
        badgeColorHex: (r['badge_color_hex'] ?? '0F203E').toString(),
      );

  PackageVoucherModel _voucherFromRow(Map<String, dynamic> r) =>
      PackageVoucherModel(
        id: (r['id'] as num?)?.toInt(),
        voucherCode: (r['voucher_code'] ?? '').toString(),
        packageCode: (r['package_code'] ?? '').toString(),
      );

  QuizHistoryModel _historyFromRow(Map<String, dynamic> r) => QuizHistoryModel(
        id: (r['id'] as num?)?.toInt(),
        userEmail: (r['user_email'] ?? '').toString(),
        quizTitle: (r['quiz_title'] ?? '').toString(),
        courseCode: (r['course_code'] ?? '').toString(),
        score: (r['score'] as num?)?.toInt() ?? 0,
        correctCount: (r['correct_count'] as num?)?.toInt() ?? 0,
        totalQuestions: (r['total_questions'] as num?)?.toInt() ?? 0,
        mode: (r['mode'] ?? 'Santai').toString(),
        completedAt: (r['completed_at'] ?? '').toString(),
      );

  FsrsCardModel _fsrsFromRow(Map<String, dynamic> r) => FsrsCardModel(
        id: (r['id'] as num?)?.toInt(),
        userEmail: (r['user_email'] ?? '').toString(),
        questionText: (r['question_text'] ?? '').toString(),
        courseCode: (r['course_code'] ?? '').toString(),
        stabilityDays: (r['stability_days'] as num?)?.toDouble() ?? 1.0,
        difficulty: (r['difficulty'] as num?)?.toDouble() ?? 0.55,
        reps: (r['reps'] as num?)?.toInt() ?? 0,
        lapses: (r['lapses'] as num?)?.toInt() ?? 0,
        lastReviewAt: (r['last_review_at'] ?? '').toString(),
        nextReviewAt: (r['next_review_at'] ?? '').toString(),
        lastConfidence: (r['last_confidence'] ?? 'Yakin').toString(),
      );

  QuizTelemetryModel _telemetryFromRow(Map<String, dynamic> r) =>
      QuizTelemetryModel(
        id: (r['id'] as num?)?.toInt(),
        userEmail: (r['user_email'] ?? '').toString(),
        courseCode: (r['course_code'] ?? '').toString(),
        quizTitle: (r['quiz_title'] ?? '').toString(),
        irtTheta: (r['irt_theta'] as num?)?.toDouble() ?? 0.0,
        irtScore: (r['irt_score'] as num?)?.toInt() ?? 0,
        brierScore: (r['brier_score'] as num?)?.toDouble() ?? 0.0,
        calibrationPct: (r['calibration_pct'] as num?)?.toInt() ?? 0,
        misconceptionCount: (r['misconception_count'] as num?)?.toInt() ?? 0,
        rapidGuessCount: (r['rapid_guess_count'] as num?)?.toInt() ?? 0,
        medianRtMs: (r['median_rt_ms'] as num?)?.toInt() ?? 0,
        isAdaptive: (r['is_adaptive'] as num?)?.toInt() ?? 0,
        createdAt: (r['created_at'] ?? '').toString(),
      );

  UiShowcaseItemModel _showcaseFromRow(Map<String, dynamic> r) =>
      UiShowcaseItemModel(
        id: (r['id'] as num?)?.toInt(),
        widgetKey: (r['widget_key'] ?? '').toString(),
        title: (r['title'] ?? '').toString(),
        category: (r['category'] ?? '').toString(),
        description: (r['description'] ?? '').toString(),
        codeSnippet: (r['code_snippet'] ?? '').toString(),
        linkedCoursesCsv: (r['linked_courses_csv'] ?? '').toString(),
        isEnabled: (r['is_enabled'] as num?)?.toInt() ?? 1,
      );

  // ===========================================================================
  // ADMIN & STATISTIK DASBOR
  // ===========================================================================

  Future<Map<String, dynamic>> getAdminStats() async {
    final db = await database;
    final users = Sqflite.firstIntValue(
            await db.rawQuery('SELECT COUNT(*) FROM users')) ??
        0;
    final classes = Sqflite.firstIntValue(
            await db.rawQuery('SELECT COUNT(*) FROM classes')) ??
        0;
    final vouchers = Sqflite.firstIntValue(
            await db.rawQuery('SELECT COUNT(*) FROM package_vouchers')) ??
        0;
    final questions = Sqflite.firstIntValue(
            await db.rawQuery('SELECT COUNT(*) FROM questions')) ??
        0;
    return {
      'users': users,
      'classes': classes,
      'vouchers': vouchers,
      'questions': questions,
    };
  }

  Future<List<ClassModel>> getAllClasses() async {
    final db = await database;
    final rows = await db.query('classes', orderBy: 'id DESC');
    return rows.map(_classFromRow).toList();
  }

  Future<void> insertClass(ClassModel cls) async {
    final db = await database;
    await db.insert(
      'classes',
      {
        'class_code': cls.classCode.trim().toUpperCase(),
        'class_name': cls.className.trim(),
        'course_code': cls.courseCode.trim().toUpperCase(),
        'lecturer_name': cls.lecturerName.trim(),
        'description': cls.description.trim(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<ClassMemberModel>> getClassMembers(String classCode) async {
    final db = await database;
    final rows = await db.query(
      'class_members',
      where: 'UPPER(class_code) = ?',
      whereArgs: [classCode.trim().toUpperCase()],
      orderBy: 'latest_score DESC, user_name ASC',
    );
    return rows
        .map(
          (r) => ClassMemberModel(
            id: (r['id'] as num?)?.toInt(),
            classCode: (r['class_code'] ?? '').toString(),
            userEmail: (r['user_email'] ?? '').toString(),
            userName: (r['user_name'] ?? '').toString(),
            latestScore: (r['latest_score'] as num?)?.toInt() ?? 0,
            joinedAt: (r['joined_at'] ?? '').toString(),
          ),
        )
        .toList();
  }

  Future<List<LearningPackageModel>> getAllPackages() async {
    final db = await database;
    final rows = await db.query('learning_packages', orderBy: 'id ASC');
    return rows.map(_packageFromRow).toList();
  }

  Future<void> insertPackage(LearningPackageModel pkg) async {
    final db = await database;
    await db.insert(
      'learning_packages',
      {
        'package_code': pkg.packageCode.trim().toUpperCase(),
        'title': pkg.title.trim(),
        'subtitle': pkg.subtitle.trim(),
        'tier': pkg.tier.trim(),
        'price_label': pkg.priceLabel.trim(),
        'course_codes_csv': pkg.courseCodesCsv.trim(),
        'badge_color_hex': pkg.badgeColorHex.trim(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<PackageVoucherModel>> getAllVouchers() async {
    final db = await database;
    final rows = await db.query('package_vouchers', orderBy: 'id DESC');
    return rows.map(_voucherFromRow).toList();
  }

  Future<void> createVoucher(String voucherCode, String packageCode) async {
    final db = await database;
    await db.insert(
      'package_vouchers',
      {
        'voucher_code': voucherCode.trim().toUpperCase(),
        'package_code': packageCode.trim().toUpperCase(),
        'is_used': 0,
        'used_by_email': '',
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // ===========================================================================
  // KURIKULUM: MATA KULIAH, MODUL MADING & BANK SOAL
  // ===========================================================================

  Future<List<CourseModel>> getAllCourses() async {
    final db = await database;
    final rows =
        await db.query('courses', orderBy: 'semester ASC, course_code ASC');
    return rows.map(_courseFromRow).toList();
  }

  Future<bool> insertCourse(CourseModel course) async {
    final db = await database;
    final code = course.courseCode.trim().toUpperCase();
    final existing = await db.query(
      'courses',
      where: 'UPPER(course_code) = ?',
      whereArgs: [code],
    );
    if (existing.isNotEmpty) return false;

    await db.insert('courses', {
      'course_code': code,
      'course_name': course.courseName.trim(),
      'semester': course.semester,
      'rumpun_ilmu': course.rumpunIlmu.trim(),
      'description': course.description.trim(),
      'youtube_url': course.youtubeUrl.trim(),
    });
    return true;
  }

  Future<void> updateCourse(
    CourseModel course, {
    String? originalCourseCode,
  }) async {
    final db = await database;
    final newCode = course.courseCode.trim().toUpperCase();
    final targetCode =
        (originalCourseCode ?? course.courseCode).trim().toUpperCase();

    await db.update(
      'courses',
      {
        'course_code': newCode,
        'course_name': course.courseName.trim(),
        'semester': course.semester,
        'rumpun_ilmu': course.rumpunIlmu.trim(),
        'description': course.description.trim(),
        'youtube_url': course.youtubeUrl.trim(),
      },
      where: 'UPPER(course_code) = ?',
      whereArgs: [targetCode],
    );

    if (newCode != targetCode) {
      await db.update(
        'modules',
        {'course_code': newCode},
        where: 'UPPER(course_code) = ?',
        whereArgs: [targetCode],
      );
      await db.update(
        'questions',
        {'course_code': newCode},
        where: 'UPPER(course_code) = ?',
        whereArgs: [targetCode],
      );
    }
  }

  Future<void> deleteCourse(String courseCode) async {
    final db = await database;
    final code = courseCode.trim().toUpperCase();
    await db
        .delete('courses', where: 'UPPER(course_code) = ?', whereArgs: [code]);
    await db
        .delete('modules', where: 'UPPER(course_code) = ?', whereArgs: [code]);
    await db
        .delete('questions', where: 'UPPER(course_code) = ?', whereArgs: [code]);
  }

  Future<List<ModuleModel>> getAllModules() async {
    final db = await database;
    final rows = await db.query('modules', orderBy: 'id ASC');
    return rows.map(_moduleFromRow).toList();
  }

  Future<void> insertModule(ModuleModel module) async {
    final db = await database;
    await db.insert('modules', {
      'course_code': module.courseCode.trim().toUpperCase(),
      'title': module.title.trim(),
      'summary': module.summary.trim(),
      'analogy': module.analogy.trim(),
      'content_body': module.contentBody.trim(),
      'code_snippet': module.codeSnippet.trim(),
      'code_language': module.codeLanguage.trim().isEmpty
          ? 'dart'
          : module.codeLanguage.trim(),
      'difficulty':
          module.difficulty.trim().isEmpty ? 'Dasar' : module.difficulty.trim(),
      'estimated_minutes': module.estimatedMinutes,
      'youtube_url': module.youtubeUrl.trim(),
    });
  }

  Future<void> updateModule(ModuleModel module) async {
    if (module.id == null) return;
    final db = await database;
    await db.update(
      'modules',
      {
        'course_code': module.courseCode.trim().toUpperCase(),
        'title': module.title.trim(),
        'summary': module.summary.trim(),
        'analogy': module.analogy.trim(),
        'content_body': module.contentBody.trim(),
        'code_snippet': module.codeSnippet.trim(),
        'code_language': module.codeLanguage.trim().isEmpty
            ? 'dart'
            : module.codeLanguage.trim(),
        'difficulty': module.difficulty.trim().isEmpty
            ? 'Dasar'
            : module.difficulty.trim(),
        'estimated_minutes': module.estimatedMinutes,
        'youtube_url': module.youtubeUrl.trim(),
      },
      where: 'id = ?',
      whereArgs: [module.id],
    );
  }

  Future<void> deleteModule(int id) async {
    final db = await database;
    await db.delete('modules', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<QuestionModel>> getAllQuestions(
      {bool includeDrafts = false}) async {
    final db = await database;
    final rows = includeDrafts
        ? await db.query('questions', orderBy: 'id DESC')
        : await db.query(
            'questions',
            where: 'is_published = 1',
            orderBy: 'id DESC',
          );
    return rows.map(_questionFromRow).toList();
  }

  Future<void> insertQuestion(QuestionModel q) async {
    final db = await database;
    await db.insert('questions', {
      'course_code': q.courseCode.trim().toUpperCase(),
      'question_type': q.questionType.trim().isEmpty
          ? 'multiple_choice'
          : q.questionType.trim(),
      'difficulty':
          q.difficulty.trim().isEmpty ? 'Dasar' : q.difficulty.trim(),
      'question_text': q.questionText.trim(),
      'code_block': q.codeBlock.trim(),
      'option_a': q.optionA.trim(),
      'option_b': q.optionB.trim(),
      'option_c': q.optionC.trim(),
      'option_d': q.optionD.trim(),
      'correct_option': q.correctOption.trim().toUpperCase(),
      'explanation': q.explanation.trim(),
      'is_published': q.isPublished,
    });
  }

  Future<void> updateQuestion(QuestionModel q) async {
    if (q.id == null) return;
    final db = await database;
    await db.update(
      'questions',
      {
        'course_code': q.courseCode.trim().toUpperCase(),
        'question_type': q.questionType.trim().isEmpty
            ? 'multiple_choice'
            : q.questionType.trim(),
        'difficulty':
            q.difficulty.trim().isEmpty ? 'Dasar' : q.difficulty.trim(),
        'question_text': q.questionText.trim(),
        'code_block': q.codeBlock.trim(),
        'option_a': q.optionA.trim(),
        'option_b': q.optionB.trim(),
        'option_c': q.optionC.trim(),
        'option_d': q.optionD.trim(),
        'correct_option': q.correctOption.trim().toUpperCase(),
        'explanation': q.explanation.trim(),
        'is_published': q.isPublished,
      },
      where: 'id = ?',
      whereArgs: [q.id],
    );
  }

  Future<void> deleteQuestion(int id) async {
    final db = await database;
    await db.delete('questions', where: 'id = ?', whereArgs: [id]);
  }

  // ===========================================================================
  // AUTENTIKASI, PROFIL, VOUCHER & KELAS MAHASISWA
  // ===========================================================================

  Future<UserModel?> getUserByEmail(String email) async {
    final db = await database;
    final rows = await db.query(
      'users',
      where: 'LOWER(email) = ?',
      whereArgs: [email.trim().toLowerCase()],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return _userFromRow(rows.first);
  }

  Future<UserModel?> loginUser(String email, String password) async {
    final db = await database;
    final rows = await db.query(
      'users',
      where: 'LOWER(email) = ? AND password = ?',
      whereArgs: [email.trim().toLowerCase(), password.trim()],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return _userFromRow(rows.first);
  }

  Future<UserModel?> registerUser(UserModel user) async {
    final db = await database;
    final cleanEmail = user.email.trim().toLowerCase();
    final existing = await getUserByEmail(cleanEmail);
    if (existing != null) return null;

    final createdAt = user.createdAt.isEmpty
        ? DateTime.now().toIso8601String()
        : user.createdAt;
    final id = await db.insert('users', {
      'name': user.name.trim(),
      'email': cleanEmail,
      'password': user.password.trim(),
      'student_level': user.studentLevel.trim(),
      'created_at': createdAt,
    });
    return UserModel(
      id: id,
      name: user.name.trim(),
      email: cleanEmail,
      password: user.password.trim(),
      studentLevel: user.studentLevel.trim(),
      createdAt: createdAt,
    );
  }

  Future<bool> updateUserProfile({
    required String oldEmail,
    required String newName,
    required String newEmail,
    required String studentLevel,
  }) async {
    final db = await database;
    final oldClean = oldEmail.trim().toLowerCase();
    final newClean = newEmail.trim().toLowerCase();

    if (oldClean != newClean) {
      final conflict = await getUserByEmail(newClean);
      if (conflict != null) return false;
    }

    final count = await db.update(
      'users',
      {
        'name': newName.trim(),
        'email': newClean,
        'student_level': studentLevel.trim(),
      },
      where: 'LOWER(email) = ?',
      whereArgs: [oldClean],
    );

    if (count == 0) {
      await db.insert('users', {
        'name': newName.trim(),
        'email': newClean,
        'password': '',
        'student_level': studentLevel.trim(),
        'created_at': DateTime.now().toIso8601String(),
      });
    }
    return true;
  }

  Future<void> updateUserPassword(String email, String newPassword) async {
    final db = await database;
    await db.update(
      'users',
      {'password': newPassword.trim()},
      where: 'LOWER(email) = ?',
      whereArgs: [email.trim().toLowerCase()],
    );
  }

  Future<bool> resetPasswordByEmail({
    required String email,
    required String newPassword,
  }) async {
    final db = await database;
    final cleanEmail = email.trim().toLowerCase();
    final user = await getUserByEmail(cleanEmail);
    if (user == null) return false;
    await db.update(
      'users',
      {'password': newPassword.trim()},
      where: 'LOWER(email) = ?',
      whereArgs: [cleanEmail],
    );
    return true;
  }

  Future<AdminModel?> loginAdmin(String email, String accessCode) async {
    final db = await database;
    final cleanEmail = email.trim().toLowerCase();
    final cleanCode = accessCode.trim();
    final rows = await db.query(
      'admins',
      where: 'LOWER(email) = ? AND access_code = ?',
      whereArgs: [cleanEmail, cleanCode],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final r = rows.first;
    return AdminModel(
      id: (r['id'] as num?)?.toInt(),
      name: (r['name'] ?? 'Administrator SobatTI').toString(),
      email: (r['email'] ?? cleanEmail).toString(),
      accessCode: (r['access_code'] ?? '').toString(),
      title: (r['title'] ?? 'Lead Platform & Content Director').toString(),
    );
  }

  Future<UserModel> loginOrRegisterSocialUser({
    required String name,
    required String email,
    required String provider,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    final existing = await getUserByEmail(cleanEmail);
    if (existing != null) return existing;

    final db = await database;
    final nowIso = DateTime.now().toIso8601String();
    final id = await db.insert('users', {
      'name': name.trim().isEmpty ? 'Mahasiswa SobatTI' : name.trim(),
      'email': cleanEmail,
      'password': 'OAUTH_${provider.toUpperCase()}',
      'student_level': 'Mahasiswa Aktif TI',
      'created_at': nowIso,
    });
    return UserModel(
      id: id,
      name: name.trim().isEmpty ? 'Mahasiswa SobatTI' : name.trim(),
      email: cleanEmail,
      password: '',
      studentLevel: 'Mahasiswa Aktif TI',
      createdAt: nowIso,
    );
  }

  Future<String?> redeemVoucher(String code, String userEmail) async {
    final db = await database;
    final cleanCode = code.trim().toUpperCase();
    final rows = await db.query(
      'package_vouchers',
      where: 'UPPER(voucher_code) = ? AND is_used = 0',
      whereArgs: [cleanCode],
      limit: 1,
    );
    if (rows.isEmpty) return null;

    final pkgCode = (rows.first['package_code'] ?? '').toString();
    await db.update(
      'package_vouchers',
      {
        'is_used': 1,
        'used_by_email': userEmail.trim().toLowerCase(),
      },
      where: 'id = ?',
      whereArgs: [rows.first['id']],
    );
    return pkgCode;
  }

  Future<List<ClassModel>> getJoinedClasses(String userEmail) async {
    final db = await database;
    final rows = await db.rawQuery('''
      SELECT c.*
      FROM classes c
      INNER JOIN class_members cm ON UPPER(c.class_code) = UPPER(cm.class_code)
      WHERE LOWER(cm.user_email) = ?
      ORDER BY cm.id DESC
    ''', [userEmail.trim().toLowerCase()]);
    return rows.map(_classFromRow).toList();
  }

  Future<bool> joinClass(
    String classCode,
    String userEmail,
    String userName,
  ) async {
    final db = await database;
    final cleanCode = classCode.trim().toUpperCase();
    final clsRows = await db.query(
      'classes',
      where: 'UPPER(class_code) = ?',
      whereArgs: [cleanCode],
      limit: 1,
    );
    if (clsRows.isEmpty) return false;

    await db.insert(
      'class_members',
      {
        'class_code': cleanCode,
        'user_email': userEmail.trim().toLowerCase(),
        'user_name': userName.trim(),
        'latest_score': 0,
        'joined_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
    return true;
  }

  // ===========================================================================
  // RIWAYAT KUIS, FSRS & TELEMETRI PSIKOMETRIK
  // ===========================================================================

  Future<List<QuizHistoryModel>> getUserQuizHistory(String userEmail) async {
    final db = await database;
    final rows = await db.query(
      'quiz_history',
      where: 'LOWER(user_email) = ?',
      whereArgs: [userEmail.trim().toLowerCase()],
      orderBy: 'id DESC',
    );
    return rows.map(_historyFromRow).toList();
  }

  Future<void> insertQuizHistory(QuizHistoryModel attempt) async {
    final db = await database;
    await db.insert('quiz_history', {
      'user_email': attempt.userEmail.trim().toLowerCase(),
      'quiz_title': attempt.quizTitle,
      'course_code': attempt.courseCode.trim().toUpperCase(),
      'score': attempt.score,
      'correct_count': attempt.correctCount,
      'total_questions': attempt.totalQuestions,
      'mode': attempt.mode,
      'completed_at': attempt.completedAt,
    });
  }

  Future<List<FsrsCardModel>> getUserFsrsCards(String userEmail) async {
    final db = await database;
    final rows = await db.query(
      'fsrs_cards',
      where: 'LOWER(user_email) = ?',
      whereArgs: [userEmail.trim().toLowerCase()],
      orderBy: 'next_review_at ASC',
    );
    return rows.map(_fsrsFromRow).toList();
  }

  Future<void> upsertFsrsCard(FsrsCardModel card) async {
    final db = await database;
    await db.insert(
      'fsrs_cards',
      {
        'user_email': card.userEmail.trim().toLowerCase(),
        'question_text': card.questionText,
        'course_code': card.courseCode.trim().toUpperCase(),
        'stability_days': card.stabilityDays,
        'difficulty': card.difficulty,
        'reps': card.reps,
        'lapses': card.lapses,
        'last_review_at': card.lastReviewAt,
        'next_review_at': card.nextReviewAt,
        'last_confidence': card.lastConfidence,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<QuizTelemetryModel>> getUserQuizTelemetry(
      String userEmail) async {
    final db = await database;
    final rows = await db.query(
      'quiz_telemetry',
      where: 'LOWER(user_email) = ?',
      whereArgs: [userEmail.trim().toLowerCase()],
      orderBy: 'id DESC',
    );
    return rows.map(_telemetryFromRow).toList();
  }

  Future<void> insertQuizTelemetry(QuizTelemetryModel telemetry) async {
    final db = await database;
    await db.insert('quiz_telemetry', {
      'user_email': telemetry.userEmail.trim().toLowerCase(),
      'course_code': telemetry.courseCode.trim().toUpperCase(),
      'quiz_title': telemetry.quizTitle,
      'irt_theta': telemetry.irtTheta,
      'irt_score': telemetry.irtScore,
      'brier_score': telemetry.brierScore,
      'calibration_pct': telemetry.calibrationPct,
      'misconception_count': telemetry.misconceptionCount,
      'rapid_guess_count': telemetry.rapidGuessCount,
      'median_rt_ms': telemetry.medianRtMs,
      'is_adaptive': telemetry.isAdaptive,
      'created_at': telemetry.createdAt,
    });
  }

  // ===========================================================================
  // LAB UI/UX SHOWCASE
  // ===========================================================================

  Future<List<UiShowcaseItemModel>> getUiShowcaseItems({
    bool onlyEnabled = false,
  }) async {
    final db = await database;
    final rows = onlyEnabled
        ? await db.query(
            'ui_showcase_items',
            where: 'is_enabled = 1',
            orderBy: 'id ASC',
          )
        : await db.query('ui_showcase_items', orderBy: 'id ASC');
    return rows.map(_showcaseFromRow).toList();
  }

  Future<void> updateUiShowcaseItem(UiShowcaseItemModel item) async {
    if (item.id == null) return;
    final db = await database;
    await db.update(
      'ui_showcase_items',
      {
        'linked_courses_csv': item.linkedCoursesCsv,
        'description': item.description,
        'code_snippet': item.codeSnippet,
      },
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<void> toggleUiShowcaseItem(int id, bool isEnabled) async {
    final db = await database;
    await db.update(
      'ui_showcase_items',
      {'is_enabled': isEnabled ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ===========================================================================
  // ENGINE KUIS TERSTRUKTUR PER MATA KULIAH
  // ===========================================================================

  Future<CourseQuizRule> getCourseQuizRule(String courseCode) async {
    final db = await database;
    final cleanCode = courseCode.trim().toUpperCase();
    final rows = await db.query(
      'course_quiz_rules',
      where: 'UPPER(course_code) = ?',
      whereArgs: [cleanCode],
      limit: 1,
    );
    if (rows.isNotEmpty) {
      return CourseQuizRule.fromMap(rows.first);
    }
    final defaultRule = CourseQuizRule.defaultFor(cleanCode);
    await db.insert(
      'course_quiz_rules',
      defaultRule.toMap(),
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
    return defaultRule;
  }

  Future<void> saveCourseQuizRule(CourseQuizRule rule) async {
    final db = await database;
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
    final cleanCode = courseCode.trim().toUpperCase();
    final cleanEmail = userEmail.trim().toLowerCase();

    final total = Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT COUNT(*) FROM questions WHERE UPPER(course_code) = ? AND is_published = 1',
            [cleanCode],
          ),
        ) ??
        0;

    final mastered = Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT COUNT(*) FROM course_question_progress WHERE LOWER(user_email) = ? AND UPPER(course_code) = ? AND is_mastered = 1',
            [cleanEmail, cleanCode],
          ),
        ) ??
        0;

    return {
      'total': total,
      'mastered': mastered > total ? total : mastered,
    };
  }

  Future<int> getTodayAttemptCount({
    required String userEmail,
    required String courseCode,
  }) async {
    final db = await database;
    final cleanCode = courseCode.trim().toUpperCase();
    final cleanEmail = userEmail.trim().toLowerCase();
    final today = DateTime.now().toIso8601String().substring(0, 10);

    return Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT COUNT(*) FROM course_quiz_attempts WHERE LOWER(user_email) = ? AND UPPER(course_code) = ? AND attempt_date = ?',
            [cleanEmail, cleanCode, today],
          ),
        ) ??
        0;
  }

  Future<void> resetCourseQuestionHistory({
    required String userEmail,
    required String courseCode,
  }) async {
    final db = await database;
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
    final cleanCode = courseCode.trim().toUpperCase();
    final cleanEmail = userEmail.trim().toLowerCase();
    final rule = await getCourseQuizRule(cleanCode);

    if (rule.maxAttemptsPerDay > 0) {
      final usedToday = await getTodayAttemptCount(
        userEmail: cleanEmail,
        courseCode: cleanCode,
      );
      if (usedToday >= rule.maxAttemptsPerDay) {
        throw StateError(
          'Kuota percobaan kuis harian untuk mata kuliah ini sudah habis.',
        );
      }
    }

    final rawQuestions = await db.query(
      'questions',
      where: 'UPPER(course_code) = ? AND is_published = 1',
      whereArgs: [cleanCode],
    );

    if (rawQuestions.isEmpty) {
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
        masteredRows.map((r) => (r['question_id'] ?? '').toString()).toSet();

    final rng = Random();
    List<Map<String, dynamic>> candidatePool = List<Map<String, dynamic>>.from(rawQuestions);

    if (rule.avoidRepeat && masteredIds.isNotEmpty) {
      final unmastered = candidatePool
          .where((r) => !masteredIds.contains((r['id'] ?? '').toString()))
          .toList();
      if (unmastered.length >= rule.questionCount) {
        candidatePool = unmastered;
      } else if (unmastered.isNotEmpty) {
        final masteredFallback = candidatePool
            .where((r) => masteredIds.contains((r['id'] ?? '').toString()))
            .toList()
          ..shuffle(rng);
        candidatePool = [...unmastered, ...masteredFallback];
      }
    }

    final dasarPool = candidatePool
        .where((r) =>
            QuizDifficulty.fromString((r['difficulty'] ?? 'Dasar').toString()) ==
            QuizDifficulty.dasar)
        .toList()
      ..shuffle(rng);

    final menengahPool = candidatePool
        .where((r) =>
            QuizDifficulty.fromString((r['difficulty'] ?? 'Dasar').toString()) ==
            QuizDifficulty.menengah)
        .toList()
      ..shuffle(rng);

    final hotsPool = candidatePool
        .where((r) =>
            QuizDifficulty.fromString((r['difficulty'] ?? 'Dasar').toString()) ==
            QuizDifficulty.hots)
        .toList()
      ..shuffle(rng);

    final selectedRows = <Map<String, dynamic>>[];
    final pickedIds = <String>{};

    void takeFrom(List<Map<String, dynamic>> pool, int quota) {
      for (final row in pool) {
        if (selectedRows.length >= rule.questionCount) break;
        if (quota <= 0) break;
        final idStr = (row['id'] ?? '').toString();
        if (pickedIds.add(idStr)) {
          selectedRows.add(row);
          quota--;
        }
      }
    }

    takeFrom(dasarPool, rule.quotaDasar);
    takeFrom(menengahPool, rule.quotaMenengah);
    takeFrom(hotsPool, rule.quotaHots);

    if (selectedRows.length < rule.questionCount) {
      final remainder = List<Map<String, dynamic>>.from(candidatePool)
        ..shuffle(rng);
      for (final row in remainder) {
        if (selectedRows.length >= rule.questionCount) break;
        final idStr = (row['id'] ?? '').toString();
        if (pickedIds.add(idStr)) {
          selectedRows.add(row);
        }
      }
    }

    selectedRows.shuffle(rng);

    final builtQuestions = selectedRows.map((row) {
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
    }).toList();

    final effectiveMode = rule.allowModeSwitch
        ? (overrideMode ?? rule.defaultMode)
        : rule.defaultMode;

    return CourseQuizSession(
      courseCode: cleanCode,
      mode: effectiveMode,
      rule: rule,
      questions: builtQuestions,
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
    final cleanEmail = userEmail.trim().toLowerCase();
    final cleanCode = courseCode.trim().toUpperCase();
    final nowIso = DateTime.now().toIso8601String();
    final today = nowIso.substring(0, 10);

    await db.insert('course_quiz_attempts', {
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
      await db.insert(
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
      await db.rawInsert('''
        INSERT INTO course_question_progress (
          user_email, course_code, question_id, is_mastered, wrong_count, updated_at
        ) VALUES (?, ?, ?, 0, 1, ?)
        ON CONFLICT(user_email, course_code, question_id)
        DO UPDATE SET wrong_count = wrong_count + 1, updated_at = excluded.updated_at
      ''', [cleanEmail, cleanCode, qId, nowIso]);
    }

    await db.insert('quiz_history', {
      'user_email': cleanEmail,
      'quiz_title': 'Evaluasi MK $cleanCode',
      'course_code': cleanCode,
      'score': score.round(),
      'correct_count': correctCount,
      'total_questions': totalQuestions,
      'mode': mode == 'exam' ? 'Ujian' : 'Latihan',
      'completed_at': nowIso,
    });
  }
}

