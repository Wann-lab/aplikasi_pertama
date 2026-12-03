import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/app_theme.dart';
import '../../models/app_models.dart';
import '../../providers/auth_provider.dart';
import '../../providers/curriculum_provider.dart';
import '../../providers/quiz_provider.dart';
import '../../services/tts_service.dart';
import '../../widgets/code_snippet_box.dart';
import 'quiz_setup_dialog.dart';

class CourseSummaryScreen extends StatefulWidget {
  final CourseModel course;
  final ModuleModel module;
  final String youtubeUrl;

  const CourseSummaryScreen({
    super.key,
    required this.course,
    required this.module,
    required this.youtubeUrl,
  });

  @override
  State<CourseSummaryScreen> createState() => _CourseSummaryScreenState();
}

class _CourseSummaryScreenState extends State<CourseSummaryScreen> {
  @override
  void dispose() {
    TtsService.instance.stop();
    super.dispose();
  }

  Future<void> _openYoutube() async {
    final uri = Uri.parse(widget.youtubeUrl);
    try {
      final launched =
          await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!launched && mounted) {
        await Clipboard.setData(ClipboardData(text: widget.youtubeUrl));
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content:
                Text('Link YouTube disalin ke clipboard! Tempel di browser.'),
          ),
        );
      }
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: widget.youtubeUrl));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Link YouTube disalin ke clipboard!'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final curr = context.watch<CurriculumProvider>();
    final quizProv = context.watch<QuizProvider>();

    final cardBg = isDark ? AppColors.cyberCard : Colors.white;
    final cardBorder =
        isDark ? AppColors.cyberBorder : const Color(0xFFE6E2D6);

    return Scaffold(
      body: Column(
        children: [
          // Top Navy Header (matching Screenshot 5)
          Container(
            padding: EdgeInsets.fromLTRB(
              16,
              MediaQuery.of(context).padding.top + 10,
              16,
              18,
            ),
            decoration: const BoxDecoration(
              color: AppColors.midnightNavy,
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(24),
              ),
            ),
            child: Row(
              children: [
                InkWell(
                  onTap: () => Navigator.pop(context),
                  borderRadius: BorderRadius.circular(22),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.arrow_back_rounded,
                      color: AppColors.midnightNavy,
                      size: 22,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.module.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.jakarta(
                          fontSize: 17.5,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        'Rangkuman ${widget.course.courseName}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.jakarta(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.champagneGold,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Dengarkan Rangkuman',
                  onPressed: () {
                    TtsService.instance.speak(
                      '${widget.module.title}. ${widget.module.analogy}. ${widget.module.contentBody}',
                    );
                  },
                  icon: const Icon(
                    Icons.volume_up_rounded,
                    color: AppColors.champagneGold,
                  ),
                ),
              ],
            ),
          ),

          // Scrollable Structured Summary Cards
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
              children: [
                // Direct YouTube Learning Video Card
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF991B1B), Color(0xFFDC2626)],
                    ),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.12),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.play_arrow_rounded,
                          color: Color(0xFFDC2626),
                          size: 32,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Video Pembelajaran YouTube',
                              style: AppTheme.jakarta(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Tonton penjelasan visual ${widget.course.courseName}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTheme.jakarta(
                                fontSize: 11.5,
                                color: Colors.white.withValues(alpha: 0.9),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _openYoutube,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFF991B1B),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Tonton',
                          style: TextStyle(fontWeight: FontWeight.w900),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // 2-Column Visual Summary Highlights (like Screenshot 5 grid)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _summaryMiniCard(
                        cardBg: cardBg,
                        cardBorder: cardBorder,
                        badgeNumber: '1',
                        badgeTitle: 'Bidang Ilmu',
                        body:
                            '${widget.course.courseName}\n${widget.course.rumpunIlmu}',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _summaryMiniCard(
                        cardBg: cardBg,
                        cardBorder: cardBorder,
                        badgeNumber: '2',
                        badgeTitle: 'Fokus Materi',
                        body: widget.module.summary.isNotEmpty
                            ? widget.module.summary
                            : widget.course.description,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Analogi Konsep Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.softGold,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: AppColors.champagneGold,
                      width: 1.4,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.midnightNavy,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Analogi Mudah Dipahami',
                              style: AppTheme.jakarta(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.champagneGold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        widget.module.analogy,
                        style: AppTheme.jakarta(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.midnightNavy,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Intisari & Penjelasan Lengkap Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: cardBorder, width: 1.2),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.midnightNavy,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Intisari Materi Utama',
                          style: AppTheme.jakarta(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.champagneGold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        widget.module.contentBody,
                        style: AppTheme.jakarta(
                          fontSize: 14,
                          height: 1.55,
                        ),
                      ),
                      if (widget.module.codeSnippet.trim().isNotEmpty) ...[
                        const SizedBox(height: 12),
                        CodeSnippetBox(
                          code: widget.module.codeSnippet,
                          language: widget.module.codeLanguage,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Bottom Gold CTA Button "Kerjakan Kuis Akhir (10 Soal Acak)" (matching Screenshot 5)
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 14),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.champagneGold,
                    foregroundColor: AppColors.midnightNavy,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                      side: const BorderSide(
                        color: AppColors.midnightNavy,
                        width: 1.5,
                      ),
                    ),
                  ),
                  onPressed: () {
                    context
                        .read<AuthProvider>()
                        .markCourseStudied(widget.course.courseCode);
                    final tenQuestions =
                        quizProv.get10RandomizedQuestionsForCourse(
                      course: widget.course,
                      allCourses: curr.allCourses,
                      count: 10,
                    );
                    QuizSetupDialog.show(
                      context,
                      quizTitle: 'Kuis Akhir: ${widget.module.title}',
                      courseCode: widget.course.courseCode,
                      questions: tenQuestions,
                    );
                  },
                  child: Text(
                    'Kerjakan Kuis Akhir (10 Soal Acak)',
                    style: AppTheme.jakarta(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: AppColors.midnightNavy,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryMiniCard({
    required Color cardBg,
    required Color cardBorder,
    required String badgeNumber,
    required String badgeTitle,
    required String body,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: cardBorder, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: AppColors.midnightNavy,
                  borderRadius: BorderRadius.circular(6),
                ),
                alignment: Alignment.center,
                child: Text(
                  badgeNumber,
                  style: AppTheme.mono(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w900,
                    color: AppColors.champagneGold,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  badgeTitle,
                  style: AppTheme.jakarta(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            body,
            maxLines: 5,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.jakarta(
              fontSize: 12.5,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
