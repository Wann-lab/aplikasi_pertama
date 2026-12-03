import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../models/app_models.dart';
import '../../providers/auth_provider.dart';
import '../../providers/curriculum_provider.dart';
import '../../providers/quiz_provider.dart';
import 'course_mading_screen.dart';

class RumpunCoursesScreen extends StatefulWidget {
  final String rumpunTitle;
  final String displayTitle;
  final IconData headerIcon;

  const RumpunCoursesScreen({
    super.key,
    required this.rumpunTitle,
    required this.displayTitle,
    required this.headerIcon,
  });

  @override
  State<RumpunCoursesScreen> createState() => _RumpunCoursesScreenState();
}

class _RumpunCoursesScreenState extends State<RumpunCoursesScreen> {
  String _searchQuery = '';

  IconData _courseThumbIcon(CourseModel c) {
    switch (c.rumpunIlmu) {
      case 'Pemrograman & Algoritma':
        return Icons.code_rounded;
      case 'Matematika & Komputasi':
        return Icons.functions_rounded;
      case 'Sistem & Jaringan':
        return Icons.memory_rounded;
      case 'Rekayasa Perangkat Lunak':
        return Icons.layers_rounded;
      case 'Data Science & AI':
        return Icons.hub_rounded;
      case 'Keamanan Siber':
        return Icons.lock_rounded;
      default:
        return Icons.auto_stories_rounded;
    }
  }

  Color _courseAccent(int idx) {
    const palette = [
      Color(0xFF0F203E),
      Color(0xFF1D4ED8),
      Color(0xFF0E7490),
      Color(0xFF6D28D9),
      Color(0xFFB45309),
      Color(0xFF15803D),
    ];
    return palette[idx % palette.length];
  }

  @override
  Widget build(BuildContext context) {
    final curr = context.watch<CurriculumProvider>();
    final auth = context.watch<AuthProvider>();
    final quizProv = context.watch<QuizProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final filtered = curr.allCourses.where((c) {
      final matchRumpun = widget.rumpunTitle == 'Semua Rumpun' ||
          c.rumpunIlmu == widget.rumpunTitle;
      final q = _searchQuery.trim().toLowerCase();
      final matchQuery = q.isEmpty ||
          c.courseName.toLowerCase().contains(q) ||
          c.description.toLowerCase().contains(q);
      return matchRumpun && matchQuery;
    }).toList();

    final cardBg = isDark ? AppColors.cyberCard : Colors.white;
    final cardBorder =
        isDark ? AppColors.cyberBorder : const Color(0xFFE6E2D6);

    return Scaffold(
      body: Column(
        children: [
          // Top Navy/Blue Gradient Banner (matching Screenshot 2)
          Container(
            padding: EdgeInsets.fromLTRB(
              16,
              MediaQuery.of(context).padding.top + 10,
              16,
              20,
            ),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF0F203E),
                  Color(0xFF1B3A70),
                  Color(0xFF254E93),
                ],
              ),
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(26),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Back Button + Search Input Pill
                Row(
                  children: [
                    InkWell(
                      onTap: () => Navigator.pop(context),
                      borderRadius: BorderRadius.circular(22),
                      child: Container(
                        width: 42,
                        height: 42,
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
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        height: 44,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.search_rounded,
                              color: AppColors.midnightNavy,
                              size: 21,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                onChanged: (v) =>
                                    setState(() => _searchQuery = v),
                                style: AppTheme.jakarta(
                                  fontSize: 13.5,
                                  color: AppColors.inkDark,
                                ),
                                decoration: InputDecoration(
                                  hintText:
                                      'Cari nama mata kuliah atau topik...',
                                  hintStyle: AppTheme.jakarta(
                                    fontSize: 13,
                                    color: AppColors.slateMuted,
                                  ),
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  filled: false,
                                  contentPadding: EdgeInsets.zero,
                                  isDense: true,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // Subject Title + Subtitle + Decorative Icon Box
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.displayTitle,
                            style: AppTheme.jakarta(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Kurikulum Informatika • ${filtered.length} Mata Kuliah',
                            style: AppTheme.jakarta(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.champagneGold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: AppColors.champagneGold.withValues(alpha: 0.6),
                          width: 1.4,
                        ),
                      ),
                      child: Icon(
                        widget.headerIcon,
                        color: AppColors.champagneGold,
                        size: 32,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),


          // Section Header "Semua Mata Kuliah"
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 8),
            child: Row(
              children: [
                Text(
                  'Semua Mata Kuliah',
                  style: AppTheme.jakarta(
                    fontSize: 17.5,
                    fontWeight: FontWeight.w900,
                    color: isDark ? Colors.white : AppColors.midnightNavy,
                  ),
                ),
                const Spacer(),
                Text(
                  '${filtered.length} Materi',
                  style: AppTheme.jakarta(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.slateMuted,
                  ),
                ),
              ],
            ),
          ),

          // Course Cards List (matching Screenshot 2 cards)
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Text(
                      'Tidak ada mata kuliah yang cocok dengan pencarian.',
                      style: AppTheme.jakarta(color: AppColors.slateMuted),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, idx) {
                      final course = filtered[idx];
                      final isDone =
                          auth.completedModules.contains(course.courseCode);
                      final bestScore =
                          quizProv.bestScoreForCourse(course.courseCode);
                      final progress = isDone
                          ? 1.0
                          : (bestScore > 0 ? bestScore / 100.0 : 0.0);
                      final pct = (progress * 100).round();
                      final accent = _courseAccent(idx);

                      return Material(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(20),
                        child: InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    CourseMadingScreen(course: course),
                              ),
                            );
                          },
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              border:
                                  Border.all(color: cardBorder, width: 1.2),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.04),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Top Ribbon Tag (like "1 Sub-bab Gratis" in Screenshot 2)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 4),
                                  decoration: const BoxDecoration(
                                    color: AppColors.midnightNavy,
                                    borderRadius: BorderRadius.only(
                                      topLeft: Radius.circular(18),
                                      bottomRight: Radius.circular(14),
                                    ),
                                  ),
                                  child: Text(
                                    course.rumpunIlmu,
                                    style: AppTheme.mono(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.champagneGold,
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(14, 10, 14, 14),
                                  child: Row(
                                    children: [
                                      // Left Illustration / Icon Box
                                      Container(
                                        width: 58,
                                        height: 58,
                                        decoration: BoxDecoration(
                                          color: accent.withValues(alpha: 0.12),
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          border: Border.all(
                                            color:
                                                accent.withValues(alpha: 0.35),
                                          ),
                                        ),
                                        child: Icon(
                                          _courseThumbIcon(course),
                                          color: isDark
                                              ? AppColors.champagneGold
                                              : accent,
                                          size: 28,
                                        ),
                                      ),
                                      const SizedBox(width: 14),
                                      // Middle Title + Sub-badge + Progress Bar
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    course.courseName,
                                                    maxLines: 2,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: AppTheme.jakarta(
                                                      fontSize: 15,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                      color: isDark
                                                          ? Colors.white
                                                          : AppColors
                                                              .midnightNavy,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 4),
                                                const Icon(
                                                  Icons.bolt_rounded,
                                                  size: 16,
                                                  color:
                                                      AppColors.champagneGold,
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 6),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 2),
                                              decoration: BoxDecoration(
                                                color: AppColors.softGold,
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                              ),
                                              child: Text(
                                                'Rangkuman + Video + 10 Soal',
                                                style: AppTheme.jakarta(
                                                  fontSize: 10.5,
                                                  fontWeight: FontWeight.w800,
                                                  color: AppColors.midnightNavy,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: ClipRRect(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            6),
                                                    child:
                                                        LinearProgressIndicator(
                                                      value: progress,
                                                      minHeight: 6,
                                                      backgroundColor: isDark
                                                          ? Colors.white12
                                                          : const Color(
                                                              0xFFE5E7EB),
                                                      valueColor:
                                                          const AlwaysStoppedAnimation<
                                                              Color>(
                                                        AppColors.emeraldPass,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 10),
                                                Text(
                                                  '$pct%',
                                                  style: AppTheme.mono(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w800,
                                                    color: AppColors.slateMuted,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      // Right Circular Action Icon
                                      Container(
                                        width: 34,
                                        height: 34,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: AppColors.champagneGold,
                                            width: 1.5,
                                          ),
                                        ),
                                        child: Icon(
                                          Icons.arrow_forward_rounded,
                                          size: 18,
                                          color: isDark
                                              ? AppColors.champagneGold
                                              : AppColors.midnightNavy,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
