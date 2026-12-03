import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../models/app_models.dart';
import '../../providers/auth_provider.dart';
import '../../providers/curriculum_provider.dart';
import '../../providers/quiz_provider.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/neo_brutal_card.dart';
import 'course_mading_screen.dart';
import 'quiz_setup_dialog.dart';

class MadingCatalogTab extends StatefulWidget {
  const MadingCatalogTab({super.key});

  @override
  State<MadingCatalogTab> createState() => _MadingCatalogTabState();
}

class _MadingCatalogTabState extends State<MadingCatalogTab> {
  final Set<String> _expandedGroups = {
    'Pemrograman & Algoritma',
    'Matematika & Komputasi',
    'Sistem & Jaringan',
    'Rekayasa Perangkat Lunak',
    'Data Science & AI',
    'Keamanan Siber',
    'Literasi & Umum',
  };

  IconData _iconForRumpun(String rumpun) {
    switch (rumpun) {
      case 'Pemrograman & Algoritma':
        return Icons.code_rounded;
      case 'Matematika & Komputasi':
        return Icons.functions_rounded;
      case 'Sistem & Jaringan':
        return Icons.lan_rounded;
      case 'Rekayasa Perangkat Lunak':
        return Icons.architecture_rounded;
      case 'Data Science & AI':
        return Icons.psychology_rounded;
      case 'Keamanan Siber':
        return Icons.shield_rounded;
      default:
        return Icons.menu_book_rounded;
    }
  }

  void _startCourseQuiz(
    BuildContext context,
    CourseModel course,
    CurriculumProvider curr,
    QuizProvider quizProv,
  ) {
    final directQuestions = quizProv.questionsForCourse(course.courseCode);
    final quizQuestions = directQuestions.isNotEmpty
        ? directQuestions
        : quizProv.getFilteredMixedQuestions(
            allCourses: curr.allCourses,
            rumpunIlmu: course.rumpunIlmu,
            limit: 5,
          );

    if (quizQuestions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Soal untuk mata kuliah ini sedang disiapkan.'),
        ),
      );
      return;
    }

    QuizSetupDialog.show(
      context,
      quizTitle: 'Kuis ${course.courseName}',
      courseCode: course.courseCode,
      questions: quizQuestions,
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final curr = context.watch<CurriculumProvider>();
    final quizProv = context.watch<QuizProvider>();
    final isEasy = context.watch<ThemeProvider>().isEasyMode;

    final orderedGroups = curr.rumpunCategories;

    final Map<String, List<CourseModel>> groupedCourses = {};
    for (final groupName in orderedGroups) {
      final items = curr.filteredCourses
          .where((c) => c.rumpunIlmu == groupName)
          .toList();
      if (items.isNotEmpty) {
        groupedCourses[groupName] = items;
      }
    }
    for (final c in curr.filteredCourses) {
      if (!groupedCourses.containsKey(c.rumpunIlmu)) {
        groupedCourses.putIfAbsent(c.rumpunIlmu, () => []).add(c);
      }
    }

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 96),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mading Materi & Evaluasi',
                      style: AppTheme.jakarta(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Dikelompokkan per judul besar bidang keilmuan',
                      style: AppTheme.jakarta(
                        fontSize: 12.5,
                        color: AppColors.slateMuted,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () {
                  setState(() {
                    if (_expandedGroups.length >= groupedCourses.length) {
                      _expandedGroups.clear();
                    } else {
                      _expandedGroups.addAll(groupedCourses.keys);
                    }
                  });
                },
                child: Text(
                  _expandedGroups.length >= groupedCourses.length
                      ? 'Tutup Semua'
                      : 'Buka Semua',
                  style: AppTheme.jakarta(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppColors.midnightNavy,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Search Box
          TextField(
            onChanged: curr.setSearchQuery,
            decoration: const InputDecoration(
              hintText: 'Cari nama mata kuliah atau topik...',
              prefixIcon: Icon(Icons.search_rounded),
            ),
          ),
          const SizedBox(height: 10),

          // Filter Chips untuk Judul Besar Bidang
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: curr.availableRumpunList.map((rumpun) {
                final selected = curr.selectedRumpun == rumpun;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    selected: selected,
                    selectedColor: AppColors.midnightNavy,
                    label: Text(
                      rumpun,
                      style: AppTheme.jakarta(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: selected ? Colors.white : AppColors.inkDark,
                      ),
                    ),
                    onSelected: (_) {
                      curr.setSelectedRumpun(rumpun);
                      if (rumpun != 'Semua Rumpun') {
                        setState(() => _expandedGroups.add(rumpun));
                      }
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 8),

          const SizedBox(height: 14),

          if (groupedCourses.isEmpty)
            NeoBrutalCard(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 18),
                child: Center(
                  child: Text(
                    'Tidak ada mata kuliah yang cocok dengan filter.',
                    style: AppTheme.jakarta(
                        fontSize: 13, color: AppColors.slateMuted),
                  ),
                ),
              ),
            )
          else
            ...groupedCourses.entries.map((entry) {
              final groupTitle = entry.key;
              final coursesInGroup = entry.value;
              final isExpanded = _expandedGroups.contains(groupTitle);
              final totalGroupQuestions = coursesInGroup.fold<int>(
                0,
                (sum, c) =>
                    sum + quizProv.questionsForCourse(c.courseCode).length,
              );

              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Judul Besar Bidang (e.g., Pemrograman & Algoritma)
                    NeoBrutalCard(
                      backgroundColor: AppColors.midnightNavy,
                      borderColor: AppColors.champagneGold,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      onTap: () {
                        setState(() {
                          if (isExpanded) {
                            _expandedGroups.remove(groupTitle);
                          } else {
                            _expandedGroups.add(groupTitle);
                          }
                        });
                      },
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.champagneGold,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              _iconForRumpun(groupTitle),
                              color: AppColors.midnightNavy,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  groupTitle,
                                  style: AppTheme.jakarta(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '${coursesInGroup.length} Mata Kuliah • $totalGroupQuestions Soal Terkurasi',
                                  style: AppTheme.jakarta(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.champagneGold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            isExpanded
                                ? Icons.keyboard_arrow_up_rounded
                                : Icons.keyboard_arrow_down_rounded,
                            color: AppColors.champagneGold,
                            size: 26,
                          ),
                        ],
                      ),
                    ),

                    if (isExpanded)
                      Container(
                        margin: const EdgeInsets.only(left: 10, top: 8),
                        padding: const EdgeInsets.only(left: 12),
                        decoration: const BoxDecoration(
                          border: Border(
                            left: BorderSide(
                              color: AppColors.champagneGold,
                              width: 2.5,
                            ),
                          ),
                        ),
                        child: Column(
                          children: coursesInGroup.map((course) {
                            final isDone = auth.completedModules
                                .contains(course.courseCode);
                            final courseQuestions =
                                quizProv.questionsForCourse(course.courseCode);

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: NeoBrutalCard(
                                padding: const EdgeInsets.all(14),
                                shadowOffset: const Offset(3, 3),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          CourseMadingScreen(course: course),
                                    ),
                                  );
                                },
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 9, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: AppColors.softGold,
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            'Rangkuman • Video • 10 Soal Acak',
                                            style: AppTheme.jakarta(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w800,
                                              color: AppColors.midnightNavy,
                                            ),
                                          ),
                                        ),
                                        const Spacer(),
                                        if (isDone)
                                          const Icon(
                                            Icons.check_circle_rounded,
                                            color: AppColors.emeraldPass,
                                            size: 20,
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      course.courseName,
                                      style: AppTheme.jakarta(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      course.description,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTheme.jakarta(
                                        fontSize: 12,
                                        color: AppColors.slateMuted,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: OutlinedButton.icon(
                                            onPressed: () {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) =>
                                                      CourseMadingScreen(
                                                          course: course),
                                                ),
                                              );
                                            },
                                            style: OutlinedButton.styleFrom(
                                              minimumSize:
                                                  Size(0, isEasy ? 46 : 38),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 10),
                                              side: const BorderSide(
                                                color: AppColors.midnightNavy,
                                                width: 1.2,
                                              ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                              ),
                                            ),
                                            icon: const Icon(
                                              Icons.auto_stories_rounded,
                                              size: 16,
                                            ),
                                            label: const Text('Mading'),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: ElevatedButton.icon(
                                            onPressed: () => _startCourseQuiz(
                                              context,
                                              course,
                                              curr,
                                              quizProv,
                                            ),
                                            style: ElevatedButton.styleFrom(
                                              minimumSize:
                                                  Size(0, isEasy ? 46 : 38),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 10),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                              ),
                                            ),
                                            icon: const Icon(
                                              Icons.quiz_rounded,
                                              size: 16,
                                            ),
                                            label: Text(
                                              'Kuis (${courseQuestions.isNotEmpty ? courseQuestions.length : 5})',
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}
