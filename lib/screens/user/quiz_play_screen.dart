import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../models/app_models.dart';
import '../../providers/auth_provider.dart';
import '../../providers/quiz_provider.dart';
import '../../providers/theme_provider.dart';
import '../../services/thesis_analytics_engine.dart';
import '../../services/tts_service.dart';
import '../../widgets/code_snippet_box.dart';
import '../../widgets/neo_brutal_card.dart';
import 'quiz_result_screen.dart';

class QuizPlayScreen extends StatefulWidget {
  final String quizTitle;
  final String courseCode;
  final List<QuestionModel> questions;
  final bool isExamMode;
  final bool isAdaptiveMode;

  const QuizPlayScreen({
    super.key,
    required this.quizTitle,
    required this.courseCode,
    required this.questions,
    required this.isExamMode,
    this.isAdaptiveMode = false,
  });

  @override
  State<QuizPlayScreen> createState() => _QuizPlayScreenState();
}

class _QuizPlayScreenState extends State<QuizPlayScreen> {
  late List<QuestionModel> _poolQuestions;
  int _stepIndex = 0;
  final List<int> _presentedPoolIndices = [];
  final Map<int, String> _selectedAnswers = {};
  final Map<int, String> _confidenceLevels = {};
  final Map<int, int> _elapsedMsPerStep = {};
  final Stopwatch _itemStopwatch = Stopwatch();

  double _liveTheta = 0.0;
  Timer? _timer;
  int _remainingSeconds = 0;
  bool _isFinishing = false;
  bool _isRecoveringPool = false;

  @override
  void initState() {
    super.initState();
    _poolQuestions = List<QuestionModel>.from(widget.questions);
    _initSessionPool();
  }

  void _initSessionPool() {
    _presentedPoolIndices.clear();
    if (_poolQuestions.isEmpty) {
      _recoverEmptyQuestions();
      return;
    }

    if (widget.isAdaptiveMode) {
      final firstIdx = ThesisAnalyticsEngine.selectNextAdaptiveIndex(
        currentTheta: 0.0,
        pool: _poolQuestions,
        answeredIndices: const <int>{},
      );
      _presentedPoolIndices.add(
        (firstIdx >= 0 && firstIdx < _poolQuestions.length) ? firstIdx : 0,
      );
    } else {
      for (int i = 0; i < _poolQuestions.length; i++) {
        _presentedPoolIndices.add(i);
      }
    }

    _itemStopwatch.start();

    if (widget.isExamMode) {
      _remainingSeconds = _poolQuestions.length * 60;
      _timer?.cancel();
      _timer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (!mounted) {
          t.cancel();
          return;
        }
        if (_remainingSeconds <= 1) {
          t.cancel();
          _finishQuiz();
        } else {
          setState(() => _remainingSeconds--);
        }
      });
    }
  }

  Future<void> _recoverEmptyQuestions() async {
    if (_isRecoveringPool) return;
    setState(() => _isRecoveringPool = true);
    try {
      final quizProv = context.read<QuizProvider>();
      await quizProv.ensureQuestionsLoaded();
      List<QuestionModel> fallback =
          quizProv.questionsForCourse(widget.courseCode);
      if (fallback.isEmpty && quizProv.allQuestions.isNotEmpty) {
        fallback = quizProv.allQuestions.take(10).toList();
      }
      if (!mounted) return;
      if (fallback.isNotEmpty) {
        setState(() {
          _poolQuestions = fallback;
          _isRecoveringPool = false;
        });
        _initSessionPool();
        return;
      }
    } catch (_) {
      // Abaikan jika gagal memuat ulang
    }
    if (mounted) {
      setState(() => _isRecoveringPool = false);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _itemStopwatch.stop();
    _safeStopTts();
    super.dispose();
  }

  void _safeStopTts() {
    try {
      TtsService.instance.stop();
    } catch (_) {
      // Abaikan error plugin TTS agar tidak memblokir navigasi soal
    }
  }

  void _safeSpeakTts(String text) {
    try {
      TtsService.instance.speak(text);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Fitur suara (TTS) tidak tersedia di perangkat ini.'),
        ),
      );
    }
  }

  void _recordStepTime() {
    _itemStopwatch.stop();
    _elapsedMsPerStep[_stepIndex] = (_elapsedMsPerStep[_stepIndex] ?? 0) +
        _itemStopwatch.elapsedMilliseconds;
    _itemStopwatch.reset();
  }

  String _formatTime(int sec) {
    final m = (sec ~/ 60).toString().padLeft(2, '0');
    final s = (sec % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _updateLiveAdaptiveTheta() {
    if (!widget.isAdaptiveMode) return;
    final answeredQuestions = <QuestionModel>[];
    final answeredCorrectness = <bool>[];
    for (int s = 0; s < _presentedPoolIndices.length; s++) {
      final chosen = _selectedAnswers[s];
      if (chosen == null || chosen.isEmpty) continue;
      final q = _poolQuestions[_presentedPoolIndices[s]];
      answeredQuestions.add(q);
      answeredCorrectness
          .add(chosen.toUpperCase() == q.correctOption.toUpperCase());
    }
    if (answeredQuestions.isNotEmpty) {
      _liveTheta = ThesisAnalyticsEngine.estimateTheta(
          answeredQuestions, answeredCorrectness);
    }
  }

  int _pickFallbackNextIndex() {
    final visited = _presentedPoolIndices.toSet();
    for (int i = 0; i < _poolQuestions.length; i++) {
      if (!visited.contains(i)) return i;
    }
    return -1;
  }

  Future<void> _finishQuiz() async {
    if (_isFinishing) return;
    setState(() => _isFinishing = true);

    _timer?.cancel();
    _recordStepTime();
    _safeStopTts();

    final orderedQuestions = <QuestionModel>[];
    final orderedAnswers = <int, String>{};
    final wrongQuestions = <QuestionModel>[];
    final correctnessList = <bool>[];
    final confidenceList = <String>[];
    final durationsMs = <int>[];

    int correct = 0;

    for (int s = 0; s < _presentedPoolIndices.length; s++) {
      final q = _poolQuestions[_presentedPoolIndices[s]];
      final chosen = _selectedAnswers[s] ?? '';
      final conf = _confidenceLevels[s] ?? 'Yakin';
      final isCorrect = chosen.toUpperCase() == q.correctOption.toUpperCase();

      orderedQuestions.add(q);
      orderedAnswers[s] = chosen;
      correctnessList.add(isCorrect);
      confidenceList.add(conf);
      durationsMs.add(_elapsedMsPerStep[s] ?? 3500);

      if (isCorrect) {
        correct++;
      } else {
        wrongQuestions.add(q);
      }
    }

    final total = orderedQuestions.length;
    final rawScore = total == 0 ? 0 : ((correct / total) * 100).round();

    final irtTheta =
        ThesisAnalyticsEngine.estimateTheta(orderedQuestions, correctnessList);
    final irtScore = ThesisAnalyticsEngine.thetaToScaledScore(irtTheta);
    final metaReport = ThesisAnalyticsEngine.evaluateMetacognition(
      correctnessList: correctnessList,
      confidenceList: confidenceList,
    );
    final telemetryReport =
        ThesisAnalyticsEngine.analyzeResponseTimes(durationsMs);

    final finalScore = widget.isAdaptiveMode ? irtScore : rawScore;

    final userEmail =
        context.read<AuthProvider>().currentUser?.email ?? 'mahasiswa@ranah.id';
    final quizProv = context.read<QuizProvider>();

    try {
      await quizProv.saveQuizAttempt(
        QuizHistoryModel(
          userEmail: userEmail,
          quizTitle: widget.quizTitle,
          courseCode: widget.courseCode,
          score: finalScore,
          correctCount: correct,
          totalQuestions: total,
          mode: widget.isAdaptiveMode
              ? 'Adaptif IRT'
              : (widget.isExamMode ? 'Ujian' : 'Santai'),
          completedAt: DateTime.now().toIso8601String(),
        ),
      );

      await quizProv.recordPsychometricSession(
        userEmail: userEmail,
        courseCode: widget.courseCode,
        quizTitle: widget.quizTitle,
        questions: orderedQuestions,
        correctnessList: correctnessList,
        confidenceList: confidenceList,
        telemetry: QuizTelemetryModel(
          userEmail: userEmail,
          courseCode: widget.courseCode,
          quizTitle: widget.quizTitle,
          irtTheta: irtTheta,
          irtScore: irtScore,
          brierScore: metaReport.brierScore,
          calibrationPct: metaReport.calibrationPct,
          misconceptionCount: metaReport.criticalMisconception,
          rapidGuessCount: telemetryReport.rapidGuessCount,
          medianRtMs: telemetryReport.medianMs,
          isAdaptive: widget.isAdaptiveMode ? 1 : 0,
          createdAt: DateTime.now().toIso8601String(),
        ),
      );

      if (finalScore >= 75 &&
          widget.courseCode.isNotEmpty &&
          widget.courseCode != 'MIXED' &&
          widget.courseCode != 'SOBATTI-QUIZ' &&
          widget.courseCode != 'FSRS-REMEDIAL') {
        if (mounted) {
          await context
              .read<AuthProvider>()
              .markModuleCompleted(widget.courseCode);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Catatan riwayat gagal tersimpan: $e')),
        );
      }
    }

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => QuizResultScreen(
          quizTitle: widget.quizTitle,
          courseCode: widget.courseCode,
          questions: orderedQuestions,
          selectedAnswers: orderedAnswers,
          wrongQuestions: wrongQuestions,
          score: finalScore,
          correctCount: correct,
          isExamMode: widget.isExamMode,
          isAdaptiveMode: widget.isAdaptiveMode,
          irtTheta: irtTheta,
          irtScore: irtScore,
          metacognitiveReport: metaReport,
          telemetryReport: telemetryReport,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEasy = context.watch<ThemeProvider>().isEasyMode;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_isRecoveringPool) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.quizTitle)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_poolQuestions.isEmpty || _presentedPoolIndices.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.quizTitle)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.quiz_outlined, size: 52, color: Colors.grey),
                const SizedBox(height: 12),
                Text(
                  'Soal belum tersedia untuk sesi ini.',
                  textAlign: TextAlign.center,
                  style: AppTheme.jakarta(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Kembali'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final safeStep = _stepIndex.clamp(0, _presentedPoolIndices.length - 1);
    final poolIdx = _presentedPoolIndices[safeStep];
    final q = _poolQuestions[poolIdx];
    final selectedLetter = _selectedAnswers[safeStep] ?? '';
    final selectedConfidence = _confidenceLevels[safeStep] ?? 'Yakin';
    final irtParams = ThesisAnalyticsEngine.getItemParams(q);
    final showInstantExplanation = !widget.isExamMode &&
        !widget.isAdaptiveMode &&
        selectedLetter.isNotEmpty;
    final isAnswerCorrect =
        selectedLetter.toUpperCase() == q.correctOption.toUpperCase();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Soal ${safeStep + 1} / ${_poolQuestions.length}',
          style: AppTheme.jakarta(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        actions: [
          if (widget.isAdaptiveMode)
            Container(
              margin: const EdgeInsets.only(right: 8, top: 8, bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF1E3A5F),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.champagneGold, width: 1.2),
              ),
              child: Center(
                child: Text(
                  'θ=${_liveTheta >= 0 ? '+' : ''}${_liveTheta.toStringAsFixed(2)}',
                  style: AppTheme.mono(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppColors.champagneGold,
                  ),
                ),
              ),
            ),
          if (widget.isExamMode)
            Container(
              margin: const EdgeInsets.only(right: 14, top: 8, bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _remainingSeconds < 30
                    ? AppColors.crimsonFail
                    : AppColors.midnightNavy,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.champagneGold, width: 1.2),
              ),
              child: Row(
                children: [
                  const Icon(Icons.timer_outlined,
                      size: 16, color: AppColors.champagneGold),
                  const SizedBox(width: 6),
                  Text(
                    _formatTime(_remainingSeconds),
                    style: AppTheme.mono(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
        children: [
          // Progress Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: (safeStep + 1) / _poolQuestions.length,
              minHeight: 8,
              backgroundColor: Colors.black12,
              valueColor:
                  const AlwaysStoppedAnimation<Color>(AppColors.champagneGold),
            ),
          ),
          const SizedBox(height: 16),

          // Question Card
          NeoBrutalCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.midnightNavy,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${q.questionType} • ${q.difficulty} (b=${irtParams.b.toStringAsFixed(1)})',
                        style: AppTheme.jakarta(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.champagneGold,
                        ),
                      ),
                    ),
                    const Spacer(),
                    OutlinedButton.icon(
                      onPressed: () {
                        final textToRead =
                            'Soal nomor ${safeStep + 1}. ${q.questionText}. Pilihan A: ${q.optionA}. Pilihan B: ${q.optionB}. Pilihan C: ${q.optionC}. Pilihan D: ${q.optionD}.';
                        _safeSpeakTts(textToRead);
                      },
                      style: OutlinedButton.styleFrom(
                        minimumSize: Size(96, isEasy ? 54 : 38),
                        side: const BorderSide(
                            color: AppColors.midnightNavy, width: 1.2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.volume_up_rounded, size: 18),
                      label: const Text('Dengarkan'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  q.questionText,
                  style: AppTheme.jakarta(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    height: 1.45,
                  ),
                ),
                if (q.codeBlock.trim().isNotEmpty) ...[
                  const SizedBox(height: 8),
                  CodeSnippetBox(code: q.codeBlock, language: 'code'),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Answer Options A, B, C, D
          ...['A', 'B', 'C', 'D'].map((letter) {
            final optText = q.optionTextByLetter(letter);
            final isSelected = selectedLetter == letter;
            final isRightLetter =
                letter.toUpperCase() == q.correctOption.toUpperCase();

            Color? cardBg;
            Color cardBorder = AppColors.midnightNavy;
            Color badgeBg = AppColors.softGold;
            Color badgeText = AppColors.midnightNavy;
            Color? optTextColor;

            if (showInstantExplanation) {
              if (isRightLetter) {
                cardBg = const Color(0xFFECFDF5);
                cardBorder = AppColors.emeraldPass;
                badgeBg = AppColors.emeraldPass;
                badgeText = Colors.white;
                optTextColor = AppColors.midnightNavy;
              } else if (isSelected) {
                cardBg = const Color(0xFFFEF2F2);
                cardBorder = AppColors.crimsonFail;
                badgeBg = AppColors.crimsonFail;
                badgeText = Colors.white;
                optTextColor = AppColors.midnightNavy;
              }
            } else if (isSelected) {
              cardBg = AppColors.midnightNavy;
              cardBorder = AppColors.champagneGold;
              badgeBg = AppColors.champagneGold;
              badgeText = AppColors.midnightNavy;
              optTextColor = Colors.white;
            }

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: NeoBrutalCard(
                backgroundColor: cardBg,
                borderColor: cardBorder,
                padding: EdgeInsets.symmetric(
                    horizontal: 14, vertical: isEasy ? 16 : 13),
                onTap: () {
                  setState(() {
                    _selectedAnswers[safeStep] = letter;
                    _confidenceLevels.putIfAbsent(safeStep, () => 'Yakin');
                  });
                },
                child: Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        letter,
                        style: AppTheme.mono(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: badgeText,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        optText,
                        style: AppTheme.jakarta(
                          fontSize: 14,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: optTextColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),

          // Pembahasan Langsung (Khusus Mode Santai)
          if (showInstantExplanation && q.explanation.trim().isNotEmpty) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isAnswerCorrect
                    ? const Color(0xFFECFDF5)
                    : const Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isAnswerCorrect
                      ? AppColors.emeraldPass
                      : const Color(0xFFD97706),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isAnswerCorrect
                        ? 'Jawaban Tepat! • Pembahasan & Rasionalisasi'
                        : 'Kunci Jawaban: ${q.correctOption.toUpperCase()} • Pembahasan & Rasionalisasi',
                    style: AppTheme.jakarta(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: AppColors.midnightNavy,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    q.explanation,
                    style: AppTheme.jakarta(
                      fontSize: 13,
                      height: 1.4,
                      color: AppColors.midnightNavy,
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 4),

          // Metacognitive Confidence Selector (Yakin / Ragu / Tebak)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: isDark ? AppColors.cyberCard : const Color(0xFFF8F6EE),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isDark ? AppColors.cyberBorder : const Color(0xFFE2DEC9),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.psychology_rounded,
                    size: 18, color: AppColors.champagneGold),
                const SizedBox(width: 6),
                Text(
                  'Keyakinan:',
                  style: AppTheme.jakarta(
                      fontSize: 12, fontWeight: FontWeight.w800),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Row(
                    children: ['Yakin', 'Ragu', 'Tebak'].map((level) {
                      final active = selectedConfidence == level;
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: InkWell(
                            onTap: () {
                              setState(
                                  () => _confidenceLevels[safeStep] = level);
                            },
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: active
                                    ? AppColors.midnightNavy
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: active
                                      ? AppColors.champagneGold
                                      : Colors.black26,
                                ),
                              ),
                              child: Text(
                                level,
                                style: AppTheme.jakarta(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: active
                                      ? AppColors.champagneGold
                                      : (isDark
                                          ? Colors.white70
                                          : AppColors.inkDark),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Navigation Controls
          Row(
            children: [
              if (safeStep > 0 && !widget.isAdaptiveMode)
                Expanded(
                  child: SizedBox(
                    height: isEasy ? 56 : 48,
                    child: OutlinedButton.icon(
                      onPressed: _isFinishing
                          ? null
                          : () {
                              _safeStopTts();
                              _recordStepTime();
                              setState(() => _stepIndex = safeStep - 1);
                              _itemStopwatch.start();
                            },
                      icon: const Icon(Icons.arrow_back_rounded),
                      label: const Text('Sebelumnya'),
                    ),
                  ),
                ),
              if (safeStep > 0 && !widget.isAdaptiveMode)
                const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: SizedBox(
                  height: isEasy ? 56 : 48,
                  child: ElevatedButton.icon(
                    onPressed: (selectedLetter.isEmpty || _isFinishing)
                        ? null
                        : () {
                            _safeStopTts();
                            _recordStepTime();
                            _updateLiveAdaptiveTheta();

                            if (safeStep < _poolQuestions.length - 1) {
                              if (widget.isAdaptiveMode &&
                                  _presentedPoolIndices.length <=
                                      safeStep + 1) {
                                int nextIdx = ThesisAnalyticsEngine
                                    .selectNextAdaptiveIndex(
                                  currentTheta: _liveTheta,
                                  pool: _poolQuestions,
                                  answeredIndices:
                                      _presentedPoolIndices.toSet(),
                                );
                                if (nextIdx < 0 ||
                                    nextIdx >= _poolQuestions.length) {
                                  nextIdx = _pickFallbackNextIndex();
                                }
                                if (nextIdx >= 0) {
                                  _presentedPoolIndices.add(nextIdx);
                                } else {
                                  _finishQuiz();
                                  return;
                                }
                              }
                              setState(() => _stepIndex = safeStep + 1);
                              _itemStopwatch.start();
                            } else {
                              _finishQuiz();
                            }
                          },
                    icon: Icon(safeStep < _poolQuestions.length - 1
                        ? Icons.arrow_forward_rounded
                        : Icons.check_circle_rounded),
                    label: Text(_isFinishing
                        ? 'Menyimpan...'
                        : (safeStep < _poolQuestions.length - 1
                            ? 'Soal Berikutnya'
                            : 'Selesai & Lihat Nilai')),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
