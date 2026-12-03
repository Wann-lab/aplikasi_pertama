import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/app_constants.dart';
import '../../core/app_theme.dart';
import '../../models/app_models.dart';
import '../../providers/auth_provider.dart';
import '../../providers/curriculum_provider.dart';
import '../../providers/theme_provider.dart';
import '../../services/thesis_analytics_engine.dart';
import '../../widgets/neo_brutal_card.dart';
import 'quiz_play_screen.dart';
import 'thesis_analytics_screen.dart';

class QuizResultScreen extends StatefulWidget {
  final String quizTitle;
  final String courseCode;
  final List<QuestionModel> questions;
  final Map<int, String> selectedAnswers;
  final List<QuestionModel> wrongQuestions;
  final int score;
  final int correctCount;
  final bool isExamMode;
  final bool isAdaptiveMode;
  final double irtTheta;
  final int irtScore;
  final MetacognitiveReport? metacognitiveReport;
  final ResponseTelemetryReport? telemetryReport;

  const QuizResultScreen({
    super.key,
    required this.quizTitle,
    required this.courseCode,
    required this.questions,
    required this.selectedAnswers,
    required this.wrongQuestions,
    required this.score,
    required this.correctCount,
    required this.isExamMode,
    this.isAdaptiveMode = false,
    this.irtTheta = 0.0,
    this.irtScore = 50,
    this.metacognitiveReport,
    this.telemetryReport,
  });

  @override
  State<QuizResultScreen> createState() => _QuizResultScreenState();
}

class _QuizResultScreenState extends State<QuizResultScreen> {
  bool _showExplanations = false;

  void _copyWhatsAppReport(String studentName) {
    final status = widget.score >= 75 ? 'LULUS ✅' : 'REMEDIAL 🔄';
    final thetaStr =
        '${widget.irtTheta >= 0 ? '+' : ''}${widget.irtTheta.toStringAsFixed(2)}';
    final calStr = widget.metacognitiveReport != null
        ? '${widget.metacognitiveReport!.calibrationPct}% (Brier: ${widget.metacognitiveReport!.brierScore.toStringAsFixed(2)})'
        : '-';
    final report = '''*RAPOR EVALUASI PSIKOMETRI SOBATTI*
Nama Peserta : $studentName
Topik Evaluasi: ${widget.quizTitle}
Mode Kuis    : ${widget.isAdaptiveMode ? 'Mode Adaptif IRT (2PL)' : (widget.isExamMode ? 'Mode Ujian (Timer)' : 'Mode Santai')}
Skor Akhir   : *${widget.score} / 100* (IRT θ: $thetaStr)
Jawaban Benar: ${widget.correctCount} dari ${widget.questions.length} soal
Kalibrasi    : $calStr
Status       : *$status*

_Dikirim dari Aplikasi Pembelajaran SobatTI_''';

    Clipboard.setData(ClipboardData(text: report));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
            'Rapor nilai & psikometri tersalin! Siap ditempel & dikirim.'),
      ),
    );
  }

  void _showDigitalCertificate(
      BuildContext context, String studentName, String trackTitle) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: const EdgeInsets.all(20),
        content: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.midnightNavy,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.champagneGold, width: 2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.workspace_premium_rounded,
                  color: AppColors.champagneGold, size: 48),
              const SizedBox(height: 8),
              Text(
                'SERTIFIKAT KELULUSAN DIGITAL',
                textAlign: TextAlign.center,
                style: AppTheme.mono(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: AppColors.champagneGold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Diberikan kepada:',
                style: AppTheme.jakarta(fontSize: 12, color: Colors.white70),
              ),
              Text(
                studentName,
                textAlign: TextAlign.center,
                style: AppTheme.jakarta(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Telah menuntaskan seluruh mata kuliah pada\n$trackTitle\ndengan predikat SANGAT MEMUASKAN.',
                textAlign: TextAlign.center,
                style: AppTheme.jakarta(fontSize: 12.5, color: Colors.white70),
              ),
              const SizedBox(height: 14),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Tutup Sertifikat'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final curr = context.watch<CurriculumProvider>();
    final isEasy = context.watch<ThemeProvider>().isEasyMode;

    final studentName = auth.currentUser?.name ?? 'Mahasiswa SobatTI';
    final passed = widget.score >= 75;
    final meta = widget.metacognitiveReport;
    final telem = widget.telemetryReport;

    String? completedTrackTitle;
    for (final track in AppConstants.rumpunIlmuList) {
      if (track == 'Semua Rumpun') continue;
      final coursesInTrack =
          curr.allCourses.where((c) => c.rumpunIlmu == track).toList();
      if (coursesInTrack.isNotEmpty &&
          coursesInTrack
              .every((c) => auth.completedModules.contains(c.courseCode))) {
        completedTrackTitle = track;
        break;
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Hasil Evaluasi Kuis')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 30),
        children: [
          NeoBrutalCard(
            backgroundColor: AppColors.midnightNavy,
            borderColor: AppColors.champagneGold,
            padding: const EdgeInsets.all(22),
            child: Column(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: passed ? AppColors.emeraldPass : AppColors.crimsonFail,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    passed ? 'LULUS KOMPETENSI' : 'PERLU REMEDIAL',
                    style: AppTheme.jakarta(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '${widget.score}',
                  style: AppTheme.mono(
                    fontSize: 52,
                    fontWeight: FontWeight.w900,
                    color: AppColors.champagneGold,
                  ),
                ),
                Text(
                  'Benar ${widget.correctCount} dari ${widget.questions.length} Soal',
                  style: AppTheme.jakarta(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  widget.quizTitle,
                  textAlign: TextAlign.center,
                  style: AppTheme.jakarta(fontSize: 12.5, color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Psychometric & Metacognitive Analysis Card
          if (meta != null && telem != null) ...[
            NeoBrutalCard(
              borderColor: AppColors.champagneGold,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.analytics_rounded,
                          color: AppColors.midnightNavy, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Analisis Psikometri & Kalibrasi Metakognitif',
                          style: AppTheme.jakarta(
                              fontSize: 14, fontWeight: FontWeight.w900),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _miniStat(
                          'Kemampuan IRT (θ)',
                          '${widget.irtTheta >= 0 ? '+' : ''}${widget.irtTheta.toStringAsFixed(2)} (${widget.irtScore})',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _miniStat(
                          'Kalibrasi (Brier)',
                          '${meta.calibrationPct}% (${meta.brierScore.toStringAsFixed(2)})',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _miniStat(
                          'Median Waktu',
                          '${(telem.medianMs / 1000).toStringAsFixed(1)} dtk',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      _quadrantChip(
                          'Paham & Yakin: ${meta.strongCalibrated}',
                          AppColors.emeraldPass),
                      _quadrantChip(
                          'Miskonsepsi (Salah+Yakin): ${meta.criticalMisconception}',
                          AppColors.crimsonFail),
                      _quadrantChip(
                          'Tebakan Beruntung: ${meta.luckyGuess}',
                          const Color(0xFFD97706)),
                      if (telem.rapidGuessCount > 0)
                        _quadrantChip(
                            'Rapid Guessing (<2.5s): ${telem.rapidGuessCount} soal',
                            AppColors.crimsonFail),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ThesisAnalyticsScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.radar_rounded, size: 18),
                      label: const Text('Buka Peta BKT, FSRS & DAG'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],

          if (completedTrackTitle != null) ...[
            NeoBrutalCard(
              backgroundColor: AppColors.softGold,
              onTap: () => _showDigitalCertificate(
                  context, studentName, completedTrackTitle!),
              child: Row(
                children: [
                  const Icon(Icons.workspace_premium_rounded,
                      size: 32, color: AppColors.midnightNavy),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Sertifikat Kelulusan Digital Terbit!',
                          style: AppTheme.jakarta(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.midnightNavy,
                          ),
                        ),
                        Text(
                          'Klik untuk melihat sertifikat $completedTrackTitle',
                          style: AppTheme.jakarta(
                              fontSize: 12, color: AppColors.midnightNavy),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],

          SizedBox(
            height: isEasy ? 56 : 50,
            child: ElevatedButton.icon(
              onPressed: () =>
                  setState(() => _showExplanations = !_showExplanations),
              icon: const Icon(Icons.menu_book_rounded),
              label: Text(_showExplanations
                  ? 'Sembunyikan Pembahasan'
                  : 'Lihat Pembahasan Lengkap'),
            ),
          ),
          const SizedBox(height: 10),

          if (widget.wrongQuestions.isNotEmpty) ...[
            SizedBox(
              height: isEasy ? 56 : 50,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => QuizPlayScreen(
                        quizTitle: 'Remedial: ${widget.quizTitle}',
                        courseCode: widget.courseCode,
                        questions: widget.wrongQuestions,
                        isExamMode: false,
                      ),
                    ),
                  );
                },
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(
                      color: AppColors.crimsonFail, width: 1.5),
                  foregroundColor: AppColors.crimsonFail,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                icon: const Icon(Icons.refresh_rounded),
                label: Text(
                    'Ulangi Soal yang Salah Saja (${widget.wrongQuestions.length} Soal)'),
              ),
            ),
            const SizedBox(height: 10),
          ],

          SizedBox(
            height: isEasy ? 56 : 50,
            child: OutlinedButton.icon(
              onPressed: () => _copyWhatsAppReport(studentName),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(
                    color: AppColors.emeraldPass, width: 1.5),
                foregroundColor: AppColors.emeraldPass,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              icon: const Icon(Icons.share_rounded),
              label: const Text('Kirim Rapor Psikometri ke WhatsApp'),
            ),
          ),
          const SizedBox(height: 18),

          if (_showExplanations) ...[
            Text(
              'Pembahasan Detail Setiap Soal',
              style:
                  AppTheme.jakarta(fontSize: 16.5, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            ...List.generate(widget.questions.length, (i) {
              final q = widget.questions[i];
              final userAns = widget.selectedAnswers[i] ?? '-';
              final isCorrect =
                  userAns.toUpperCase() == q.correctOption.toUpperCase();
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: NeoBrutalCard(
                  borderColor: isCorrect
                      ? AppColors.emeraldPass
                      : AppColors.crimsonFail,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            isCorrect
                                ? Icons.check_circle_rounded
                                : Icons.cancel_rounded,
                            color: isCorrect
                                ? AppColors.emeraldPass
                                : AppColors.crimsonFail,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Soal ${i + 1} • Jawaban Anda: $userAns | Kunci: ${q.correctOption}',
                            style: AppTheme.jakarta(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: isCorrect
                                  ? AppColors.emeraldPass
                                  : AppColors.crimsonFail,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        q.questionText,
                        style: AppTheme.jakarta(
                            fontSize: 14, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.softGold,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'Pembahasan: ${q.explanation}',
                          style: AppTheme.jakarta(
                            fontSize: 13,
                            color: AppColors.midnightNavy,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ],
      ),
    );
  }

  Widget _miniStat(String label, String val) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.softGold,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTheme.jakarta(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppColors.slateMuted),
          ),
          const SizedBox(height: 2),
          Text(
            val,
            style: AppTheme.mono(
                fontSize: 12,
                fontWeight: FontWeight.w900,
                color: AppColors.midnightNavy),
          ),
        ],
      ),
    );
  }

  Widget _quadrantChip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        text,
        style: AppTheme.jakarta(
            fontSize: 11, fontWeight: FontWeight.w800, color: color),
      ),
    );
  }
}
