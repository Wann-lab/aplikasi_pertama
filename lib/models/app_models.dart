class UserModel {
  final int? id;
  final String name;
  final String email;
  final String password;
  final String studentLevel; // Mahasiswa / Pelajar / Umum
  final String createdAt;

  UserModel({
    this.id,
    required this.name,
    required this.email,
    required this.password,
    this.studentLevel = 'Mahasiswa Informatika',
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'email': email,
        'password': password,
        'student_level': studentLevel,
        'created_at': createdAt,
      };

  factory UserModel.fromMap(Map<String, dynamic> map) => UserModel(
        id: map['id'] as int?,
        name: map['name'] as String,
        email: map['email'] as String,
        password: map['password'] as String,
        studentLevel: (map['student_level'] ?? 'Mahasiswa Informatika') as String,
        createdAt: (map['created_at'] ?? '') as String,
      );
}

class AdminModel {
  final int? id;
  final String name;
  final String email;
  final String accessCode;
  final String title;

  AdminModel({
    this.id,
    required this.name,
    required this.email,
    required this.accessCode,
    required this.title,
  });

  factory AdminModel.fromMap(Map<String, dynamic> map) => AdminModel(
        id: map['id'] as int?,
        name: map['name'] as String,
        email: map['email'] as String,
        accessCode: map['access_code'] as String,
        title: (map['title'] ?? 'Dosen Pengampu') as String,
      );
}

class CourseModel {
  final int? id;
  final String courseCode;
  final String courseName;
  final int semester;
  final String rumpunIlmu;
  final String description;
  final String youtubeUrl;

  CourseModel({
    this.id,
    required this.courseCode,
    required this.courseName,
    required this.semester,
    required this.rumpunIlmu,
    required this.description,
    this.youtubeUrl = '',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'course_code': courseCode,
        'course_name': courseName,
        'semester': semester,
        'rumpun_ilmu': rumpunIlmu,
        'description': description,
        'youtube_url': youtubeUrl,
      };

  factory CourseModel.fromMap(Map<String, dynamic> map) => CourseModel(
        id: map['id'] as int?,
        courseCode: map['course_code'] as String,
        courseName: map['course_name'] as String,
        semester: map['semester'] as int,
        rumpunIlmu: map['rumpun_ilmu'] as String,
        description: (map['description'] ?? '') as String,
        youtubeUrl: (map['youtube_url'] ?? '') as String,
      );
}

class ModuleModel {
  final int? id;
  final String courseCode;
  final String title;
  final String summary;
  final String analogy;
  final String contentBody;
  final String codeSnippet;
  final String codeLanguage;
  final String difficulty; // Dasar, Menengah, HOTS
  final int estimatedMinutes;
  final String youtubeUrl;

  ModuleModel({
    this.id,
    required this.courseCode,
    required this.title,
    required this.summary,
    required this.analogy,
    required this.contentBody,
    required this.codeSnippet,
    this.codeLanguage = 'dart',
    this.difficulty = 'Dasar',
    this.estimatedMinutes = 8,
    this.youtubeUrl = '',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'course_code': courseCode,
        'title': title,
        'summary': summary,
        'analogy': analogy,
        'content_body': contentBody,
        'code_snippet': codeSnippet,
        'code_language': codeLanguage,
        'difficulty': difficulty,
        'estimated_minutes': estimatedMinutes,
        'youtube_url': youtubeUrl,
      };

  factory ModuleModel.fromMap(Map<String, dynamic> map) => ModuleModel(
        id: map['id'] as int?,
        courseCode: map['course_code'] as String,
        title: map['title'] as String,
        summary: (map['summary'] ?? '') as String,
        analogy: (map['analogy'] ?? '') as String,
        contentBody: (map['content_body'] ?? '') as String,
        codeSnippet: (map['code_snippet'] ?? '') as String,
        codeLanguage: (map['code_language'] ?? 'python') as String,
        difficulty: (map['difficulty'] ?? 'Dasar') as String,
        estimatedMinutes: (map['estimated_minutes'] ?? 8) as int,
        youtubeUrl: (map['youtube_url'] ?? '') as String,
      );
}

class QuestionModel {
  final int? id;
  final String courseCode;
  final String questionType; // Konsep, Code Tracing, Studi Kasus
  final String difficulty; // Dasar, Menengah, HOTS
  final String questionText;
  final String codeBlock;
  final String optionA;
  final String optionB;
  final String optionC;
  final String optionD;
  final String correctOption; // 'A', 'B', 'C', 'D'
  final String explanation;
  final int isPublished; // 1 = published, 0 = draft (from API import)

  QuestionModel({
    this.id,
    required this.courseCode,
    required this.questionType,
    required this.difficulty,
    required this.questionText,
    this.codeBlock = '',
    required this.optionA,
    required this.optionB,
    required this.optionC,
    required this.optionD,
    required this.correctOption,
    required this.explanation,
    this.isPublished = 1,
  });

  List<String> get options => [optionA, optionB, optionC, optionD];

  String optionTextByLetter(String letter) {
    switch (letter.toUpperCase()) {
      case 'A':
        return optionA;
      case 'B':
        return optionB;
      case 'C':
        return optionC;
      case 'D':
        return optionD;
      default:
        return '';
    }
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'course_code': courseCode,
        'question_type': questionType,
        'difficulty': difficulty,
        'question_text': questionText,
        'code_block': codeBlock,
        'option_a': optionA,
        'option_b': optionB,
        'option_c': optionC,
        'option_d': optionD,
        'correct_option': correctOption,
        'explanation': explanation,
        'is_published': isPublished,
      };

  factory QuestionModel.fromMap(Map<String, dynamic> map) => QuestionModel(
        id: map['id'] as int?,
        courseCode: map['course_code'] as String,
        questionType: (map['question_type'] ?? 'Konsep') as String,
        difficulty: (map['difficulty'] ?? 'Dasar') as String,
        questionText: map['question_text'] as String,
        codeBlock: (map['code_block'] ?? '') as String,
        optionA: map['option_a'] as String,
        optionB: map['option_b'] as String,
        optionC: map['option_c'] as String,
        optionD: map['option_d'] as String,
        correctOption: map['correct_option'] as String,
        explanation: (map['explanation'] ?? '') as String,
        isPublished: (map['is_published'] ?? 1) as int,
      );
}

class LearningPackageModel {
  final int? id;
  final String packageCode;
  final String title;
  final String subtitle;
  final String tier; // 'Gratis' or 'Pro'
  final String priceLabel;
  final String courseCodesCsv; // Comma-separated course_codes
  final String badgeColorHex;

  LearningPackageModel({
    this.id,
    required this.packageCode,
    required this.title,
    required this.subtitle,
    required this.tier,
    required this.priceLabel,
    required this.courseCodesCsv,
    this.badgeColorHex = '0F203E',
  });

  List<String> get courseCodes => courseCodesCsv
      .split(',')
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList();

  Map<String, dynamic> toMap() => {
        'id': id,
        'package_code': packageCode,
        'title': title,
        'subtitle': subtitle,
        'tier': tier,
        'price_label': priceLabel,
        'course_codes_csv': courseCodesCsv,
        'badge_color_hex': badgeColorHex,
      };

  factory LearningPackageModel.fromMap(Map<String, dynamic> map) =>
      LearningPackageModel(
        id: map['id'] as int?,
        packageCode: map['package_code'] as String,
        title: map['title'] as String,
        subtitle: (map['subtitle'] ?? '') as String,
        tier: (map['tier'] ?? 'Gratis') as String,
        priceLabel: (map['price_label'] ?? 'Gratis') as String,
        courseCodesCsv: (map['course_codes_csv'] ?? '') as String,
        badgeColorHex: (map['badge_color_hex'] ?? '0F203E') as String,
      );
}

class PackageVoucherModel {
  final int? id;
  final String voucherCode;
  final String packageCode;
  final int isRedeemed;
  final String redeemedByEmail;

  PackageVoucherModel({
    this.id,
    required this.voucherCode,
    required this.packageCode,
    this.isRedeemed = 0,
    this.redeemedByEmail = '',
  });

  factory PackageVoucherModel.fromMap(Map<String, dynamic> map) =>
      PackageVoucherModel(
        id: map['id'] as int?,
        voucherCode: map['voucher_code'] as String,
        packageCode: map['package_code'] as String,
        isRedeemed: (map['is_redeemed'] ?? 0) as int,
        redeemedByEmail: (map['redeemed_by_email'] ?? '') as String,
      );
}

class ClassModel {
  final int? id;
  final String classCode; // 6-digit code
  final String className;
  final String courseCode;
  final String lecturerName;
  final String description;

  ClassModel({
    this.id,
    required this.classCode,
    required this.className,
    required this.courseCode,
    required this.lecturerName,
    this.description = '',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'class_code': classCode,
        'class_name': className,
        'course_code': courseCode,
        'lecturer_name': lecturerName,
        'description': description,
      };

  factory ClassModel.fromMap(Map<String, dynamic> map) => ClassModel(
        id: map['id'] as int?,
        classCode: map['class_code'] as String,
        className: map['class_name'] as String,
        courseCode: map['course_code'] as String,
        lecturerName: (map['lecturer_name'] ?? 'Tim Dosen Informatika') as String,
        description: (map['description'] ?? '') as String,
      );
}

class ClassMemberModel {
  final int? id;
  final String classCode;
  final String userEmail;
  final String userName;
  final int latestScore;
  final String joinedAt;

  ClassMemberModel({
    this.id,
    required this.classCode,
    required this.userEmail,
    required this.userName,
    this.latestScore = 0,
    required this.joinedAt,
  });

  factory ClassMemberModel.fromMap(Map<String, dynamic> map) =>
      ClassMemberModel(
        id: map['id'] as int?,
        classCode: map['class_code'] as String,
        userEmail: map['user_email'] as String,
        userName: map['user_name'] as String,
        latestScore: (map['latest_score'] ?? 0) as int,
        joinedAt: (map['joined_at'] ?? '') as String,
      );
}

class QuizHistoryModel {
  final int? id;
  final String userEmail;
  final String quizTitle;
  final String courseCode;
  final int score;
  final int correctCount;
  final int totalQuestions;
  final String mode; // 'Santai' or 'Ujian'
  final String completedAt;

  QuizHistoryModel({
    this.id,
    required this.userEmail,
    required this.quizTitle,
    required this.courseCode,
    required this.score,
    required this.correctCount,
    required this.totalQuestions,
    required this.mode,
    required this.completedAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'user_email': userEmail,
        'quiz_title': quizTitle,
        'course_code': courseCode,
        'score': score,
        'correct_count': correctCount,
        'total_questions': totalQuestions,
        'mode': mode,
        'completed_at': completedAt,
      };

  factory QuizHistoryModel.fromMap(Map<String, dynamic> map) =>
      QuizHistoryModel(
        id: map['id'] as int?,
        userEmail: map['user_email'] as String,
        quizTitle: map['quiz_title'] as String,
        courseCode: map['course_code'] as String,
        score: map['score'] as int,
        correctCount: map['correct_count'] as int,
        totalQuestions: map['total_questions'] as int,
        mode: (map['mode'] ?? 'Santai') as String,
        completedAt: map['completed_at'] as String,
      );
}


class UiShowcaseItemModel {
  final int? id;
  final String widgetKey;
  final String title;
  final String category;
  final String description;
  final String codeSnippet;
  final String linkedCoursesCsv;
  final int isEnabled;
  final int sortOrder;

  UiShowcaseItemModel({
    this.id,
    required this.widgetKey,
    required this.title,
    required this.category,
    required this.description,
    required this.codeSnippet,
    required this.linkedCoursesCsv,
    this.isEnabled = 1,
    this.sortOrder = 1,
  });

  List<String> get linkedCourses => linkedCoursesCsv
      .split(',')
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList();

  UiShowcaseItemModel copyWith({
    int? id,
    String? widgetKey,
    String? title,
    String? category,
    String? description,
    String? codeSnippet,
    String? linkedCoursesCsv,
    int? isEnabled,
    int? sortOrder,
  }) {
    return UiShowcaseItemModel(
      id: id ?? this.id,
      widgetKey: widgetKey ?? this.widgetKey,
      title: title ?? this.title,
      category: category ?? this.category,
      description: description ?? this.description,
      codeSnippet: codeSnippet ?? this.codeSnippet,
      linkedCoursesCsv: linkedCoursesCsv ?? this.linkedCoursesCsv,
      isEnabled: isEnabled ?? this.isEnabled,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'widget_key': widgetKey,
        'title': title,
        'category': category,
        'description': description,
        'code_snippet': codeSnippet,
        'linked_courses_csv': linkedCoursesCsv,
        'is_enabled': isEnabled,
        'sort_order': sortOrder,
      };

  factory UiShowcaseItemModel.fromMap(Map<String, dynamic> map) =>
      UiShowcaseItemModel(
        id: map['id'] as int?,
        widgetKey: map['widget_key'] as String,
        title: map['title'] as String,
        category: (map['category'] ?? 'Micro-interaction') as String,
        description: (map['description'] ?? '') as String,
        codeSnippet: (map['code_snippet'] ?? '') as String,
        linkedCoursesCsv:
            (map['linked_courses_csv'] ?? 'SBT-RPL-601,SBT-RPL-402,SBT-RPL-503')
                as String,
        isEnabled: (map['is_enabled'] ?? 1) as int,
        sortOrder: (map['sort_order'] ?? 1) as int,
      );
}

class FsrsCardModel {
  final int? id;
  final String userEmail;
  final String questionText;
  final String courseCode;
  final double stabilityDays;
  final double difficulty;
  final int reps;
  final int lapses;
  final String lastReviewAt;
  final String nextReviewAt;
  final String lastConfidence;

  FsrsCardModel({
    this.id,
    required this.userEmail,
    required this.questionText,
    required this.courseCode,
    this.stabilityDays = 1.0,
    this.difficulty = 0.5,
    this.reps = 0,
    this.lapses = 1,
    required this.lastReviewAt,
    required this.nextReviewAt,
    this.lastConfidence = 'Ragu',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'user_email': userEmail,
        'question_text': questionText,
        'course_code': courseCode,
        'stability_days': stabilityDays,
        'difficulty': difficulty,
        'reps': reps,
        'lapses': lapses,
        'last_review_at': lastReviewAt,
        'next_review_at': nextReviewAt,
        'last_confidence': lastConfidence,
      };

  factory FsrsCardModel.fromMap(Map<String, dynamic> map) => FsrsCardModel(
        id: map['id'] as int?,
        userEmail: (map['user_email'] ?? '') as String,
        questionText: (map['question_text'] ?? '') as String,
        courseCode: (map['course_code'] ?? '') as String,
        stabilityDays: ((map['stability_days'] ?? 1.0) as num).toDouble(),
        difficulty: ((map['difficulty'] ?? 0.5) as num).toDouble(),
        reps: (map['reps'] ?? 0) as int,
        lapses: (map['lapses'] ?? 1) as int,
        lastReviewAt: (map['last_review_at'] ?? '') as String,
        nextReviewAt: (map['next_review_at'] ?? '') as String,
        lastConfidence: (map['last_confidence'] ?? 'Ragu') as String,
      );
}

class QuizTelemetryModel {
  final int? id;
  final String userEmail;
  final String courseCode;
  final String quizTitle;
  final double irtTheta;
  final int irtScore;
  final double brierScore;
  final int calibrationPct;
  final int misconceptionCount;
  final int rapidGuessCount;
  final int medianRtMs;
  final int isAdaptive;
  final String createdAt;

  QuizTelemetryModel({
    this.id,
    required this.userEmail,
    required this.courseCode,
    required this.quizTitle,
    required this.irtTheta,
    required this.irtScore,
    required this.brierScore,
    required this.calibrationPct,
    required this.misconceptionCount,
    required this.rapidGuessCount,
    required this.medianRtMs,
    this.isAdaptive = 0,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'user_email': userEmail,
        'course_code': courseCode,
        'quiz_title': quizTitle,
        'irt_theta': irtTheta,
        'irt_score': irtScore,
        'brier_score': brierScore,
        'calibration_pct': calibrationPct,
        'misconception_count': misconceptionCount,
        'rapid_guess_count': rapidGuessCount,
        'median_rt_ms': medianRtMs,
        'is_adaptive': isAdaptive,
        'created_at': createdAt,
      };

  factory QuizTelemetryModel.fromMap(Map<String, dynamic> map) =>
      QuizTelemetryModel(
        id: map['id'] as int?,
        userEmail: (map['user_email'] ?? '') as String,
        courseCode: (map['course_code'] ?? '') as String,
        quizTitle: (map['quiz_title'] ?? '') as String,
        irtTheta: ((map['irt_theta'] ?? 0.0) as num).toDouble(),
        irtScore: (map['irt_score'] ?? 50) as int,
        brierScore: ((map['brier_score'] ?? 0.25) as num).toDouble(),
        calibrationPct: (map['calibration_pct'] ?? 75) as int,
        misconceptionCount: (map['misconception_count'] ?? 0) as int,
        rapidGuessCount: (map['rapid_guess_count'] ?? 0) as int,
        medianRtMs: (map['median_rt_ms'] ?? 4000) as int,
        isAdaptive: (map['is_adaptive'] ?? 0) as int,
        createdAt: (map['created_at'] ?? '') as String,
      );
}
