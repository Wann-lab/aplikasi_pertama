import 'dart:async';
import 'package:flutter/material.dart';
import '../../models/quiz_models.dart';
import '../../services/database_helper.dart';

class CourseQuizPlayScreen extends StatefulWidget {
  final String courseName;
  final String userEmail;
  final CourseQuizSession session;

  const CourseQuizPlayScreen({
    super.key,
    required this.courseName,
    required this.userEmail,
    required this.session,
  });

  @override
  State<CourseQuizPlayScreen> createState() => _CourseQuizPlayScreenState();
}

class _CourseQuizPlayScreenState extends State<CourseQuizPlayScreen> {
  int _currentIndex = 0;
  final Map<int, String> _selectedAnswers = {};
  final Set<int> _lockedPracticeIndices = {};
  bool _isSubmitting = false;
  bool _isFinished = false;
  double _finalScore = 0;
  int _correctCount = 0;
  bool _isPassed = false;

  late int _remainingSeconds;
  Timer? _timer;

  List<QuizQuestion> get _questions => widget.session.questions;
  QuizQuestion get _currentQuestion => _questions[_currentIndex];

  @override
  void initState() {
    super.initState();
    _remainingSeconds = widget.session.rule.durationSeconds;
    if (_questions.isNotEmpty) {
      _startCountdown();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startCountdown() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_remainingSeconds <= 1) {
        timer.cancel();
        setState(() => _remainingSeconds = 0);
        _submitQuiz(autoSubmitted: true);
      } else {
        setState(() => _remainingSeconds--);
      }
    });
  }

  String _formatDuration(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  void _selectOption(String optionKey) {
    if (_isFinished || _isSubmitting) return;

    if (widget.session.isPracticeMode &&
        _lockedPracticeIndices.contains(_currentIndex)) {
      return;
    }

    setState(() {
      _selectedAnswers[_currentIndex] = optionKey;
      if (widget.session.isPracticeMode) {
        _lockedPracticeIndices.add(_currentIndex);
      }
    });
  }

  Future<void> _confirmAndSubmit() async {
    final unanswered = _questions.length - _selectedAnswers.length;
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Selesaikan Kuis?'),
        content: Text(
          unanswered > 0
              ? 'Masih ada $unanswered soal yang belum dijawab. Yakin ingin mengumpulkan sekarang?'
              : 'Semua soal telah dijawab. Kumpulkan jawaban untuk menghitung nilai akhir?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Periksa Lagi'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Kumpulkan'),
          ),
        ],
      ),
    );

    if (ok == true) {
      await _submitQuiz();
    }
  }

  Future<void> _submitQuiz({bool autoSubmitted = false}) async {
    if (_isSubmitting || _isFinished) return;
    _timer?.cancel();
    setState(() => _isSubmitting = true);

    double earnedWeight = 0;
    double totalWeight = 0;
    int correct = 0;
    final masteredIds = <String>[];
    final wrongIds = <String>[];

    for (int i = 0; i < _questions.length; i++) {
      final q = _questions[i];
      final w = widget.session.rule.weightFor(q.difficulty);
      totalWeight += w;
      final chosen = _selectedAnswers[i];
      if (chosen != null && chosen == q.correctOptionKey) {
        earnedWeight += w;
        correct++;
        if (q.id.isNotEmpty) masteredIds.add(q.id);
      } else {
        if (q.id.isNotEmpty) wrongIds.add(q.id);
      }
    }

    final normalizedScore =
        totalWeight > 0 ? (earnedWeight / totalWeight) * 100.0 : 0.0;
    final roundedScore = double.parse(normalizedScore.toStringAsFixed(1));
    final passed = roundedScore >= widget.session.rule.passingScore;
    final durationUsed =
        widget.session.rule.durationSeconds - _remainingSeconds;

    try {
      await DatabaseHelper.instance.submitCourseQuizResult(
        userEmail: widget.userEmail,
        courseCode: widget.session.courseCode,
        mode: widget.session.mode,
        score: roundedScore,
        correctCount: correct,
        totalQuestions: _questions.length,
        durationUsedSeconds: durationUsed < 0 ? 0 : durationUsed,
        passed: passed,
        masteredQuestionIds: masteredIds,
        wrongQuestionIds: wrongIds,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Catatan evaluasi gagal disimpan: $e')),
        );
      }
    }

    if (!mounted) return;
    setState(() {
      _finalScore = roundedScore;
      _correctCount = correct;
      _isPassed = passed;
      _isFinished = true;
      _isSubmitting = false;
    });

    if (autoSubmitted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Waktu habis! Jawaban dikumpulkan otomatis.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.courseName)),
        body: const Center(
          child: Text('Soal tidak tersedia untuk sesi ini.'),
        ),
      );
    }

    if (_isFinished) {
      return _buildResultScreen();
    }

    final question = _currentQuestion;
    final selectedKey = _selectedAnswers[_currentIndex];
    final showPracticeFeedback = widget.session.isPracticeMode &&
        _lockedPracticeIndices.contains(_currentIndex);
    final isLowTime = _remainingSeconds <= 60;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final leave = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Keluar dari Kuis?'),
            content: const Text(
              'Progres pengerjaan sesi ini tidak akan disimpan jika kamu keluar sekarang.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('Lanjut Kuis'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: const Text('Keluar'),
              ),
            ],
          ),
        );
        if (leave == true && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.courseName,
            style: const TextStyle(fontSize: 16),
          ),
          actions: [
            Container(
              margin: const EdgeInsets.only(right: 14),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: isLowTime
                    ? Colors.red.withValues(alpha: 0.14)
                    : const Color(0xFF0F203E).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.timer_outlined,
                    size: 16,
                    color: isLowTime ? Colors.red : const Color(0xFF0F203E),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _formatDuration(_remainingSeconds),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isLowTime ? Colors.red : const Color(0xFF0F203E),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            LinearProgressIndicator(
              value: (_currentIndex + 1) / _questions.length,
              minHeight: 5,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Soal ${_currentIndex + 1} dari ${_questions.length}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color:
                              const Color(0xFF0F203E).withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${question.difficulty.label} • ${widget.session.rule.weightFor(question.difficulty)}p',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF0F203E),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Text(
                      question.questionText,
                      style: const TextStyle(fontSize: 15, height: 1.45),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...question.options.map((opt) {
                    final isSelected = selectedKey == opt.key;
                    Color borderColor = Colors.grey.shade300;
                    Color bgColor = Colors.white;

                    if (showPracticeFeedback) {
                      if (opt.isCorrect) {
                        borderColor = const Color(0xFF16A34A);
                        bgColor =
                            const Color(0xFF16A34A).withValues(alpha: 0.08);
                      } else if (isSelected && !opt.isCorrect) {
                        borderColor = Colors.red;
                        bgColor = Colors.red.withValues(alpha: 0.08);
                      }
                    } else if (isSelected) {
                      borderColor = const Color(0xFF0F203E);
                      bgColor = const Color(0xFF0F203E).withValues(alpha: 0.06);
                    }

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: InkWell(
                        onTap: () => _selectOption(opt.key),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: bgColor,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: borderColor,
                              width: isSelected ||
                                      (showPracticeFeedback && opt.isCorrect)
                                  ? 1.8
                                  : 1,
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                radius: 14,
                                backgroundColor: isSelected
                                    ? const Color(0xFF0F203E)
                                    : Colors.grey.shade200,
                                child: Text(
                                  opt.key,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: isSelected
                                        ? Colors.white
                                        : Colors.black87,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  opt.text,
                                  style: const TextStyle(fontSize: 14),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                  if (showPracticeFeedback) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.amber.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.amber.shade700),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            selectedKey == question.correctOptionKey
                                ? 'Jawaban Tepat!'
                                : 'Kurang Tepat (Kunci: ${question.correctOptionKey})',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            question.explanation,
                            style: const TextStyle(fontSize: 13, height: 1.4),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Row(
                  children: [
                    if (_currentIndex > 0)
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => setState(() => _currentIndex--),
                          child: const Text('Sebelumnya'),
                        ),
                      ),
                    if (_currentIndex > 0) const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: _isSubmitting
                            ? null
                            : _currentIndex < _questions.length - 1
                                ? () => setState(() => _currentIndex++)
                                : _confirmAndSubmit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0F203E),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: Text(
                          _currentIndex < _questions.length - 1
                              ? 'Soal Berikutnya'
                              : 'Selesai & Kumpulkan',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultScreen() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hasil Evaluasi Kuis'),
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF0F203E),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Text(
                  _isPassed ? 'LULUS KKM' : 'BELUM LULUS KKM',
                  style: TextStyle(
                    color: _isPassed
                        ? const Color(0xFF4ADE80)
                        : Colors.amberAccent,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '$_finalScore',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 44,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Benar $_correctCount dari ${_questions.length} soal • KKM ${widget.session.rule.passingScore}',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Pembahasan Lengkap',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          ...List.generate(_questions.length, (index) {
            final q = _questions[index];
            final userAns = _selectedAnswers[index];
            final isRight = userAns == q.correctOptionKey;

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  color:
                      isRight ? const Color(0xFF16A34A) : Colors.red.shade300,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Soal ${index + 1} (${q.difficulty.label})',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          isRight ? 'Benar' : 'Salah',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color:
                                isRight ? const Color(0xFF16A34A) : Colors.red,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(q.questionText),
                    const SizedBox(height: 8),
                    Text(
                      'Jawabanmu: ${userAns ?? "-"} • Kunci: ${q.correctOptionKey}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      q.explanation,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade800,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 12),
          SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0F203E),
                foregroundColor: Colors.white,
              ),
              child: const Text('Kembali ke Lobby Mata Kuliah'),
            ),
          ),
        ],
      ),
    );
  }
}
