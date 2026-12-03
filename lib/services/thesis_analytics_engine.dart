import 'dart:math' as math;
import '../core/app_constants.dart';
import '../models/app_models.dart';

class IrtItemParams {
  final double a; // Daya pembeda (discrimination)
  final double b; // Tingkat kesulitan (difficulty) dalam [-2.0, +2.0]

  const IrtItemParams({required this.a, required this.b});
}

class MetacognitiveReport {
  final int strongCalibrated; // Benar + Yakin
  final int luckyGuess; // Benar + Ragu/Tebak
  final int criticalMisconception; // Salah + Yakin
  final int awareGap; // Salah + Ragu/Tebak
  final double brierScore; // Lebih kecil lebih baik (0.0 - 1.0)
  final int calibrationPct; // 0 - 100%

  const MetacognitiveReport({
    required this.strongCalibrated,
    required this.luckyGuess,
    required this.criticalMisconception,
    required this.awareGap,
    required this.brierScore,
    required this.calibrationPct,
  });
}

class ResponseTelemetryReport {
  final int rapidGuessCount;
  final int validResponseCount;
  final int medianMs;
  final int validEngagementPct;

  const ResponseTelemetryReport({
    required this.rapidGuessCount,
    required this.validResponseCount,
    required this.medianMs,
    required this.validEngagementPct,
  });
}

class DagGapDiagnosis {
  final CourseModel weakCourse;
  final double weakMastery;
  final List<CourseModel> weakPrerequisites;

  const DagGapDiagnosis({
    required this.weakCourse,
    required this.weakMastery,
    required this.weakPrerequisites,
  });
}

class ThesisAnalyticsEngine {
  ThesisAnalyticsEngine._();

  // =========================================================================
  // 1. ITEM RESPONSE THEORY (IRT 2PL LOGISTIC MODEL & EAP ABILITY ESTIMATOR)
  // =========================================================================

  static IrtItemParams getItemParams(QuestionModel q) {
    final diff = q.difficulty.trim().toLowerCase();
    double b = 0.05;
    if (diff == 'dasar' || diff == 'mudah') {
      b = -1.15;
    } else if (diff == 'hots' || diff == 'sulit' || diff == 'mahir') {
      b = 1.25;
    }

    final qType = q.questionType.trim().toLowerCase();
    double a = 1.10;
    if (qType.contains('studi') || qType.contains('analisis')) {
      a = 1.65;
    } else if (qType.contains('code') || qType.contains('tracing')) {
      a = 1.35;
    }
    return IrtItemParams(a: a, b: b);
  }

  /// Peluang menjawab benar pada model logistik 2-parameter P(theta)
  static double probabilityCorrect(double theta, IrtItemParams p) {
    final exponent = (-p.a * (theta - p.b)).clamp(-20.0, 20.0);
    return 1.0 / (1.0 + math.exp(exponent));
  }

  /// Fungsi Informasi Fisher I(theta) = a^2 * P(theta) * (1 - P(theta))
  static double fisherInformation(double theta, IrtItemParams p) {
    final prob = probabilityCorrect(theta, p);
    return p.a * p.a * prob * (1.0 - prob);
  }

  /// Estimasi kemampuan laten theta [-3, +3] menggunakan metode Expected A Posteriori (EAP)
  static double estimateTheta(
    List<QuestionModel> questions,
    List<bool> responses,
  ) {
    if (questions.isEmpty || responses.isEmpty) return 0.0;
    final count = math.min(questions.length, responses.length);

    const int gridPoints = 61;
    const double minTheta = -3.0;
    const double maxTheta = 3.0;
    const double step = (maxTheta - minTheta) / (gridPoints - 1);

    double numerator = 0.0;
    double denominator = 0.0;

    for (int g = 0; g < gridPoints; g++) {
      final theta = minTheta + g * step;
      // Prior distribusi normal baku N(0, 1)
      double logWeight = -0.5 * theta * theta;

      for (int i = 0; i < count; i++) {
        final params = getItemParams(questions[i]);
        final p = probabilityCorrect(theta, params).clamp(1e-6, 1.0 - 1e-6);
        logWeight += responses[i] ? math.log(p) : math.log(1.0 - p);
      }

      final weight = math.exp(logWeight.clamp(-50.0, 50.0));
      numerator += theta * weight;
      denominator += weight;
    }

    if (denominator <= 0.0) return 0.0;
    return (numerator / denominator).clamp(-3.0, 3.0);
  }

  /// Konversi kemampuan laten theta [-3, +3] ke skala 0 - 100
  static int thetaToScaledScore(double theta) {
    final normalized = ((theta + 3.0) / 6.0).clamp(0.0, 1.0);
    return (normalized * 100).round();
  }

  /// Memilih indeks soal berikutnya yang memaksimalkan Informasi Fisher pada theta saat ini
  static int selectNextAdaptiveIndex({
    required double currentTheta,
    required List<QuestionModel> pool,
    required Set<int> answeredIndices,
  }) {
    int bestIdx = -1;
    double bestInfo = -1.0;

    for (int i = 0; i < pool.length; i++) {
      if (answeredIndices.contains(i)) continue;
      final info = fisherInformation(currentTheta, getItemParams(pool[i]));
      if (info > bestInfo) {
        bestInfo = info;
        bestIdx = i;
      }
    }
    return bestIdx;
  }

  // =========================================================================
  // 2. BAYESIAN KNOWLEDGE TRACING (BKT MASTERY PROBABILITY)
  // =========================================================================

  static const double pInit = 0.25;
  static const double pTransit = 0.20;
  static const double pGuess = 0.25;
  static const double pSlip = 0.10;

  static double computeBktMasteryFromScores(List<int> orderedScores) {
    double pKnown = pInit;
    for (final score in orderedScores) {
      final ratio = (score.clamp(0, 100)) / 100.0;
      final correctSteps = (ratio * 5).round();
      for (int s = 0; s < 5; s++) {
        final isCorrect = s < correctSteps;
        final double pObsGivenKnown = isCorrect ? (1.0 - pSlip) : pSlip;
        final double pObsGivenUnknown = isCorrect ? pGuess : (1.0 - pGuess);
        final double denom =
            pKnown * pObsGivenKnown + (1.0 - pKnown) * pObsGivenUnknown;
        final double pKnownGivenObs =
            denom > 0 ? (pKnown * pObsGivenKnown) / denom : pKnown;
        pKnown = pKnownGivenObs + (1.0 - pKnownGivenObs) * pTransit;
      }
    }
    return pKnown.clamp(0.05, 0.99);
  }

  static Map<String, double> computeRumpunMastery({
    required List<CourseModel> allCourses,
    required Map<String, double> courseMasteryMap,
  }) {
    final result = <String, double>{};
    for (final rumpun in AppConstants.rumpunIlmuList) {
      if (rumpun == 'Semua Rumpun') continue;
      final courses =
          allCourses.where((c) => c.rumpunIlmu == rumpun).toList();
      if (courses.isEmpty) {
        result[rumpun] = pInit;
        continue;
      }
      double sum = 0.0;
      for (final c in courses) {
        sum += courseMasteryMap[c.courseCode] ?? pInit;
      }
      result[rumpun] = (sum / courses.length).clamp(0.05, 0.99);
    }
    return result;
  }

  // =========================================================================
  // 3. FSRS SPACED REPETITION RETENTION CURVE R(t) = exp(ln(0.9) * t / S)
  // =========================================================================

  static double computeRetrievability({
    required double stabilityDays,
    required String lastReviewIso,
  }) {
    final parsed = DateTime.tryParse(lastReviewIso);
    if (parsed == null) return 0.5;
    final elapsedHours = DateTime.now().difference(parsed).inMinutes / 60.0;
    final elapsedDays = math.max(0.0, elapsedHours / 24.0);
    final safeS = math.max(0.25, stabilityDays);
    final r = math.exp(-0.1053605156578263 * (elapsedDays / safeS));
    return r.clamp(0.0, 1.0);
  }

  static ({double stability, double difficulty, DateTime nextReview})
      updateFsrsSchedule({
    required double currentStability,
    required double currentDifficulty,
    required bool isCorrect,
    required String confidence,
  }) {
    double d = currentDifficulty;
    double s = currentStability;

    if (!isCorrect) {
      d = (d + 0.18).clamp(0.1, 1.0);
      s = math.max(0.5, s * 0.45);
    } else {
      final bonus = confidence == 'Yakin'
          ? 2.4
          : (confidence == 'Ragu' ? 1.65 : 1.25);
      d = (d - 0.06).clamp(0.1, 1.0);
      s = math.min(90.0, math.max(1.0, s * bonus * (1.25 - 0.4 * d)));
    }

    final intervalHours = math.max(4, (s * 24).round());
    return (
      stability: s,
      difficulty: d,
      nextReview: DateTime.now().add(Duration(hours: intervalHours)),
    );
  }

  // =========================================================================
  // 4. CURRICULUM PREREQUISITE DIRECTED ACYCLIC GRAPH (DAG)
  // =========================================================================

  static const Map<String, List<String>> coursePrerequisitesDag = {
    'SBT-ALG-201': ['SBT-ALG-101', 'SBT-ALG-102'],
    'SBT-ALG-301': ['SBT-ALG-201'],
    'SBT-ALG-302': ['SBT-ALG-201', 'SBT-MTK-202'],
    'SBT-ALG-401': ['SBT-ALG-302', 'SBT-MTK-101'],
    'SBT-RPL-201': ['SBT-ALG-101'],
    'SBT-RPL-202': ['SBT-ALG-102'],
    'SBT-RPL-401': ['SBT-RPL-201', 'SBT-ALG-301'],
    'SBT-RPL-402': ['SBT-RPL-202'],
    'SBT-RPL-502': ['SBT-RPL-401'],
    'SBT-RPL-503': ['SBT-ALG-301', 'SBT-RPL-202', 'SBT-RPL-401'],
    'SBT-RPL-601': ['SBT-RPL-402'],
    'SBT-RPL-602': ['SBT-RPL-502', 'SBT-RPL-503'],
    'SBT-DSA-301': ['SBT-ALG-201', 'SBT-MTK-201'],
    'SBT-DSA-401': ['SBT-MTK-103', 'SBT-ALG-201'],
    'SBT-DSA-402': ['SBT-MTK-102', 'SBT-RPL-201'],
    'SBT-DSA-501': ['SBT-DSA-402', 'SBT-MTK-102'],
    'SBT-DSA-601': ['SBT-MTK-102', 'SBT-MTK-103', 'SBT-DSA-301'],
    'SBT-SYS-201': ['SBT-SYS-101'],
    'SBT-SYS-301': ['SBT-SYS-201'],
    'SBT-SYS-302': ['SBT-SYS-201', 'SBT-ALG-201'],
    'SBT-SYS-401': ['SBT-SYS-302'],
    'SBT-SYS-402': ['SBT-SYS-301', 'SBT-SYS-302'],
    'SBT-SYS-501': ['SBT-SYS-301', 'SBT-SYS-402'],
    'SBT-SYS-601': ['SBT-SYS-101', 'SBT-SYS-301'],
    'SBT-SEC-501': ['SBT-MTK-202', 'SBT-ALG-201'],
    'SBT-SEC-601': ['SBT-SEC-501', 'SBT-SYS-301', 'SBT-RPL-201'],
  };

  static List<DagGapDiagnosis> diagnosePrerequisiteGaps({
    required List<CourseModel> allCourses,
    required Map<String, double> courseMasteryMap,
  }) {
    final courseByCode = {for (final c in allCourses) c.courseCode: c};
    final diagnoses = <DagGapDiagnosis>[];

    for (final entry in coursePrerequisitesDag.entries) {
      final target = courseByCode[entry.key];
      if (target == null) continue;
      final targetMastery = courseMasteryMap[entry.key] ?? pInit;

      if (targetMastery < 0.65) {
        final weakPrereqs = <CourseModel>[];
        for (final preCode in entry.value) {
          final preCourse = courseByCode[preCode];
          final preMastery = courseMasteryMap[preCode] ?? pInit;
          if (preCourse != null && preMastery < 0.65) {
            weakPrereqs.add(preCourse);
          }
        }
        if (weakPrereqs.isNotEmpty) {
          diagnoses.add(
            DagGapDiagnosis(
              weakCourse: target,
              weakMastery: targetMastery,
              weakPrerequisites: weakPrereqs,
            ),
          );
        }
      }
    }
    return diagnoses;
  }

  // =========================================================================
  // 5. METACOGNITIVE CALIBRATION & BRIER SCORE (CONFIDENCE-WEIGHTED)
  // =========================================================================

  static double confidenceToProbability(String confidence) {
    switch (confidence) {
      case 'Yakin':
        return 0.92;
      case 'Ragu':
        return 0.55;
      case 'Tebak':
      default:
        return 0.25;
    }
  }

  static MetacognitiveReport evaluateMetacognition({
    required List<bool> correctnessList,
    required List<String> confidenceList,
  }) {
    if (correctnessList.isEmpty) {
      return const MetacognitiveReport(
        strongCalibrated: 0,
        luckyGuess: 0,
        criticalMisconception: 0,
        awareGap: 0,
        brierScore: 0.0,
        calibrationPct: 100,
      );
    }

    int strong = 0;
    int lucky = 0;
    int misconception = 0;
    int aware = 0;
    double brierSum = 0.0;

    for (int i = 0; i < correctnessList.length; i++) {
      final isCorrect = correctnessList[i];
      final conf = i < confidenceList.length ? confidenceList[i] : 'Yakin';
      final prob = confidenceToProbability(conf);
      final outcome = isCorrect ? 1.0 : 0.0;

      brierSum += (prob - outcome) * (prob - outcome);

      if (isCorrect && conf == 'Yakin') {
        strong++;
      } else if (isCorrect) {
        lucky++;
      } else if (!isCorrect && conf == 'Yakin') {
        misconception++;
      } else {
        aware++;
      }
    }

    final brier = brierSum / correctnessList.length;
    final calPct = ((1.0 - brier).clamp(0.0, 1.0) * 100).round();

    return MetacognitiveReport(
      strongCalibrated: strong,
      luckyGuess: lucky,
      criticalMisconception: misconception,
      awareGap: aware,
      brierScore: brier,
      calibrationPct: calPct,
    );
  }

  // =========================================================================
  // 6. RESPONSE-TIME TELEMETRY & RAPID GUESSING DETECTOR
  // =========================================================================

  static ResponseTelemetryReport analyzeResponseTimes(List<int> durationsMs) {
    if (durationsMs.isEmpty) {
      return const ResponseTelemetryReport(
        rapidGuessCount: 0,
        validResponseCount: 0,
        medianMs: 0,
        validEngagementPct: 100,
      );
    }

    final sorted = List<int>.from(durationsMs)..sort();
    final mid = sorted.length ~/ 2;
    final median = sorted.length.isOdd
        ? sorted[mid]
        : ((sorted[mid - 1] + sorted[mid]) ~/ 2);

    int rapid = 0;
    for (final ms in durationsMs) {
      if (ms < 2500) rapid++;
    }
    final valid = durationsMs.length - rapid;
    final pct = ((valid / durationsMs.length) * 100).round();

    return ResponseTelemetryReport(
      rapidGuessCount: rapid,
      validResponseCount: valid,
      medianMs: median,
      validEngagementPct: pct,
    );
  }
}
