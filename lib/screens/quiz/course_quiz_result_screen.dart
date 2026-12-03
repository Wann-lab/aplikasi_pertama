import 'package:flutter/material.dart';
import '../../models/quiz_models.dart';

class CourseQuizResultScreen extends StatelessWidget {
  final QuizResultSummary summary;

  const CourseQuizResultScreen({
    super.key,
    required this.summary,
  });

  @override
  Widget build(BuildContext context) {
    final bool passed = summary.isPassed;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hasil Evaluasi & Pembahasan'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Kartu Skor Berbobot & Status Lulus KKM
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: passed ? const Color(0xFF14532D) : const Color(0xFF7F1D1D),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                Text(
                  summary.courseName,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  summary.weightedScore.toStringAsFixed(1),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 44,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text(
                  'Skor Berbobot (Skala 100)',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    passed
                        ? 'LULUS KKM (${summary.passingScore})'
                        : 'BELUM LULUS KKM (${summary.passingScore})',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _StatChip(
                      label: 'Benar',
                      value: '${summary.correctCount}/${summary.totalQuestions}',
                    ),
                    _StatChip(
                      label: 'Poin Bobot',
                      value: '${summary.earnedPoints}/${summary.maxPoints}',
                    ),
                    _StatChip(
                      label: 'Durasi',
                      value: '${summary.durationUsedSeconds} dtk',
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            'Pembahasan Lengkap Per Soal',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),

          ...List.generate(summary.records.length, (index) {
            final rec = summary.records[index];
            final q = rec.question;

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(
                  color: rec.isCorrect
                      ? const Color(0xFF86EFAC)
                      : const Color(0xFFFCA5A5),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          rec.isCorrect ? Icons.check_circle : Icons.cancel,
                          color: rec.isCorrect
                              ? const Color(0xFF15803D)
                              : const Color(0xFFB91C1C),
                          size: 18,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Nomor ${index + 1} • ${q.difficulty} (+${rec.earnedPoints}/${q.pointWeight}p)',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      q.questionText,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Jawaban Anda: ${rec.selectedOption != null ? "${rec.selectedOption}. ${q.optionText(rec.selectedOption!)}" : "Tidak dijawab"}',
                      style: TextStyle(
                        fontSize: 13,
                        color: rec.isCorrect
                            ? const Color(0xFF15803D)
                            : const Color(0xFFB91C1C),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (!rec.isCorrect) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Kunci Jawaban: ${q.correctOption}. ${q.optionText(q.correctOption)}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF15803D),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    if (q.explanation.isNotEmpty) ...[
                      const Divider(height: 18),
                      Text(
                        'Pembahasan: ${q.explanation}',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade800,
                          height: 1.4,
                        ),
                      ),
                    ],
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
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Kembali ke Halaman Mata Kuliah',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String value;

  const _StatChip({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 11),
        ),
      ],
    );
  }
}
