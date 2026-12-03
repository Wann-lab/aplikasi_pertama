import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../models/app_models.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/neo_brutal_card.dart';
import 'quiz_play_screen.dart';

class QuizSetupDialog {
  static void show(
    BuildContext context, {
    required String quizTitle,
    required String courseCode,
    required List<QuestionModel> questions,
  }) {
    final isEasy = context.read<ThemeProvider>().isEasyMode;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Pilih Mode Pengerjaan Kuis',
                style:
                    AppTheme.jakarta(fontSize: 18, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 4),
              Text(
                '$quizTitle • ${questions.length} Soal Terkurasi',
                style:
                    AppTheme.jakarta(fontSize: 13, color: AppColors.slateMuted),
              ),
              const SizedBox(height: 16),

              // Mode Santai (Tanpa Timer)
              NeoBrutalCard(
                backgroundColor: AppColors.softGold,
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => QuizPlayScreen(
                        quizTitle: quizTitle,
                        courseCode: courseCode,
                        questions: questions,
                        isExamMode: false,
                      ),
                    ),
                  );
                },
                child: Row(
                  children: [
                    const Icon(Icons.spa_rounded,
                        size: 28, color: AppColors.emeraldPass),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Mode Santai (Tanpa Timer)',
                            style: AppTheme.jakarta(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: AppColors.midnightNavy,
                            ),
                          ),
                          Text(
                            'Belajar teliti dengan kalibrasi keyakinan metakognitif (Yakin / Ragu / Tebak).',
                            style: AppTheme.jakarta(
                              fontSize: 12,
                              color: AppColors.midnightNavy,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Mode Ujian Standar (Dengan Timer)
              NeoBrutalCard(
                backgroundColor: AppColors.midnightNavy,
                borderColor: AppColors.champagneGold,
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => QuizPlayScreen(
                        quizTitle: quizTitle,
                        courseCode: courseCode,
                        questions: questions,
                        isExamMode: true,
                      ),
                    ),
                  );
                },
                child: Row(
                  children: [
                    const Icon(Icons.timer_rounded,
                        size: 28, color: AppColors.champagneGold),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Mode Ujian (Dengan Timer)',
                            style: AppTheme.jakarta(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'Simulasi ujian kampus (60 detik per soal) + deteksi rapid guessing.',
                            style: AppTheme.jakarta(
                              fontSize: 12,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Mode Ujian Adaptif IRT (2PL Fisher Information)
              NeoBrutalCard(
                backgroundColor: const Color(0xFF1E3A5F),
                borderColor: AppColors.champagneGold,
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => QuizPlayScreen(
                        quizTitle: '$quizTitle (Adaptif IRT)',
                        courseCode: courseCode,
                        questions: questions,
                        isExamMode: true,
                        isAdaptiveMode: true,
                      ),
                    ),
                  );
                },
                child: Row(
                  children: [
                    const Icon(Icons.auto_graph_rounded,
                        size: 28, color: AppColors.champagneGold),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Mode Ujian Adaptif IRT (2PL)',
                                  style: AppTheme.jakarta(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.champagneGold,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.champagneGold,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  'CAT',
                                  style: AppTheme.mono(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.midnightNavy,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Tingkat kesulitan soal otomatis menyesuaikan estimasi kemampuan (θ) secara real-time.',
                            style: AppTheme.jakarta(
                              fontSize: 12,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (isEasy) const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }
}
