enum QuizDifficulty {
  dasar,
  menengah,
  hots;

  String get label {
    switch (this) {
      case QuizDifficulty.dasar:
        return 'Dasar';
      case QuizDifficulty.menengah:
        return 'Menengah';
      case QuizDifficulty.hots:
        return 'HOTS';
    }
  }

  static QuizDifficulty fromString(String raw) {
    final normalized = raw.trim().toLowerCase();
    if (normalized.contains('hots') ||
        normalized.contains('sulit') ||
        normalized == 'hard') {
      return QuizDifficulty.hots;
    }
    if (normalized.contains('menengah') ||
        normalized.contains('sedang') ||
        normalized == 'medium') {
      return QuizDifficulty.menengah;
    }
    return QuizDifficulty.dasar;
  }
}

class QuizOption {
  final String key;
  final String text;
  final bool isCorrect;

  const QuizOption({
    required this.key,
    required this.text,
    required this.isCorrect,
  });
}

class QuizQuestion {
  final String id;
  final String courseCode;
  final QuizDifficulty difficulty;
  final String questionText;
  final String codeBlock;
  final List<QuizOption> options;
  final String correctOptionKey;
  final String explanation;

  const QuizQuestion({
    required this.id,
    required this.courseCode,
    required this.difficulty,
    required this.questionText,
    this.codeBlock = '',
    required this.options,
    required this.correctOptionKey,
    this.explanation = '',
  });

  String optionText(String key) {
    final target = key.trim().toUpperCase();
    for (final opt in options) {
      if (opt.key.toUpperCase() == target) return opt.text;
    }
    return '-';
  }
}

class CourseQuizRule {
  final String courseCode;
  final int questionCount;
  final int quotaDasar;
  final int quotaMenengah;
  final int quotaHots;
  final int weightDasar;
  final int weightMenengah;
  final int weightHots;
  final int durationSeconds;
  final int passingScore;
  final bool avoidRepeat;
  final bool shuffleOptions;
  final int maxAttemptsPerDay;
  final bool allowModeSwitch;
  final String defaultMode;

  const CourseQuizRule({
    required this.courseCode,
    this.questionCount = 10,
    this.quotaDasar = 4,
    this.quotaMenengah = 4,
    this.quotaHots = 2,
    this.weightDasar = 10,
    this.weightMenengah = 15,
    this.weightHots = 25,
    this.durationSeconds = 900,
    this.passingScore = 75,
    this.avoidRepeat = true,
    this.shuffleOptions = true,
    this.maxAttemptsPerDay = 5,
    this.allowModeSwitch = true,
    this.defaultMode = 'practice',
  });

  int weightFor(QuizDifficulty difficulty) {
    switch (difficulty) {
      case QuizDifficulty.dasar:
        return weightDasar;
      case QuizDifficulty.menengah:
        return weightMenengah;
      case QuizDifficulty.hots:
        return weightHots;
    }
  }

  factory CourseQuizRule.defaultFor(String courseCode) {
    return CourseQuizRule(courseCode: courseCode.trim().toUpperCase());
  }

  factory CourseQuizRule.fromMap(Map<String, dynamic> map) {
    return CourseQuizRule(
      courseCode: (map['course_code'] ?? '').toString(),
      questionCount: (map['question_count'] as num?)?.toInt() ?? 10,
      quotaDasar: (map['quota_dasar'] as num?)?.toInt() ?? 4,
      quotaMenengah: (map['quota_menengah'] as num?)?.toInt() ?? 4,
      quotaHots: (map['quota_hots'] as num?)?.toInt() ?? 2,
      weightDasar: (map['weight_dasar'] as num?)?.toInt() ?? 10,
      weightMenengah: (map['weight_menengah'] as num?)?.toInt() ?? 15,
      weightHots: (map['weight_hots'] as num?)?.toInt() ?? 25,
      durationSeconds: (map['duration_seconds'] as num?)?.toInt() ?? 900,
      passingScore: (map['passing_score'] as num?)?.toInt() ?? 75,
      avoidRepeat: ((map['avoid_repeat'] as num?)?.toInt() ?? 1) == 1,
      shuffleOptions: ((map['shuffle_options'] as num?)?.toInt() ?? 1) == 1,
      maxAttemptsPerDay: (map['max_attempts_per_day'] as num?)?.toInt() ?? 5,
      allowModeSwitch: ((map['allow_mode_switch'] as num?)?.toInt() ?? 1) == 1,
      defaultMode: (map['default_mode'] ?? 'practice').toString(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'course_code': courseCode,
      'question_count': questionCount,
      'quota_dasar': quotaDasar,
      'quota_menengah': quotaMenengah,
      'quota_hots': quotaHots,
      'weight_dasar': weightDasar,
      'weight_menengah': weightMenengah,
      'weight_hots': weightHots,
      'duration_seconds': durationSeconds,
      'passing_score': passingScore,
      'avoid_repeat': avoidRepeat ? 1 : 0,
      'shuffle_options': shuffleOptions ? 1 : 0,
      'max_attempts_per_day': maxAttemptsPerDay,
      'allow_mode_switch': allowModeSwitch ? 1 : 0,
      'default_mode': defaultMode,
    };
  }
}

class CourseQuizSession {
  final String courseCode;
  final String mode;
  final CourseQuizRule rule;
  final List<QuizQuestion> questions;

  const CourseQuizSession({
    required this.courseCode,
    required this.mode,
    required this.rule,
    required this.questions,
  });

  bool get isPracticeMode => mode == 'practice';
}

class QuizResultQuestion {
  final String id;
  final String difficulty;
  final int pointWeight;
  final String questionText;
  final String optionA;
  final String optionB;
  final String optionC;
  final String optionD;
  final String correctOption;
  final String explanation;

  const QuizResultQuestion({
    required this.id,
    required this.difficulty,
    required this.pointWeight,
    required this.questionText,
    required this.optionA,
    required this.optionB,
    required this.optionC,
    required this.optionD,
    required this.correctOption,
    this.explanation = '',
  });

  String optionText(String letter) {
    switch (letter.trim().toUpperCase()) {
      case 'A':
        return optionA;
      case 'B':
        return optionB;
      case 'C':
        return optionC;
      case 'D':
        return optionD;
      default:
        return '-';
    }
  }
}

class QuizAnswerRecord {
  final QuizResultQuestion question;
  final String? selectedOption;
  final bool isCorrect;
  final int earnedPoints;

  const QuizAnswerRecord({
    required this.question,
    required this.selectedOption,
    required this.isCorrect,
    required this.earnedPoints,
  });
}

class QuizResultSummary {
  final String courseCode;
  final String courseName;
  final String mode;
  final double weightedScore;
  final int passingScore;
  final bool isPassed;
  final int correctCount;
  final int totalQuestions;
  final int earnedPoints;
  final int maxPoints;
  final int durationUsedSeconds;
  final List<QuizAnswerRecord> records;

  const QuizResultSummary({
    required this.courseCode,
    required this.courseName,
    required this.mode,
    required this.weightedScore,
    required this.passingScore,
    required this.isPassed,
    required this.correctCount,
    required this.totalQuestions,
    required this.earnedPoints,
    required this.maxPoints,
    required this.durationUsedSeconds,
    required this.records,
  });
}
