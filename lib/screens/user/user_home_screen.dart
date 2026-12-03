import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme.dart';
import '../../models/app_models.dart';
import '../../providers/auth_provider.dart';
import '../../providers/curriculum_provider.dart';
import '../../providers/quiz_provider.dart';
import '../../providers/theme_provider.dart';
import '../../services/api_quiz_service.dart';
import 'course_mading_screen.dart';
import 'quiz_setup_dialog.dart';
import 'study_timer_screen.dart';

class UserHomeScreen extends StatefulWidget {
  final ValueChanged<int>? onNavigateTab;

  const UserHomeScreen({super.key, this.onNavigateTab});

  @override
  State<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends State<UserHomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Color _bgColor(bool isDark) =>
      isDark ? const Color(0xFF0A1428) : const Color(0xFFF8F6F0);

  Color _surfaceColor(bool isDark) =>
      isDark ? const Color(0xFF13233F) : const Color(0xFFFFFFFF);

  Color _borderColor(bool isDark) =>
      isDark ? const Color(0xFFD4AF37) : const Color(0xFF0F203E);

  Color _primaryTextColor(bool isDark) =>
      isDark ? const Color(0xFFFFFFFF) : const Color(0xFF0F203E);

  Color _subTextColor(bool isDark) =>
      isDark ? const Color(0xFF94A3B8) : const Color(0xFF475467);

  List<BoxShadow> _cardShadow(bool isDark) {
    if (isDark) return const [];
    return const [
      BoxShadow(
        color: Color(0xFF0F203E),
        offset: Offset(0, 3),
        blurRadius: 0,
      ),
    ];
  }

  String _extractInitials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'ST';
    if (parts.length == 1) {
      return parts.first
          .substring(0, parts.first.length >= 2 ? 2 : 1)
          .toUpperCase();
    }
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  CourseModel _resolveActiveCourse(
    CurriculumProvider curr,
    AuthProvider auth,
  ) {
    if (curr.allCourses.isEmpty) {
      return CourseModel(
        courseCode: 'SBT-ALG-101',
        courseName: 'Algoritma & Pemrograman Dasar',
        semester: 1,
        rumpunIlmu: 'Pemrograman & Algoritma',
        description: 'Fondasi logika pemrograman terstruktur.',
      );
    }
    for (final course in curr.allCourses) {
      if (!auth.completedModules.contains(course.courseCode)) {
        return course;
      }
    }
    return curr.allCourses.first;
  }

  void _openFilterModal(BuildContext context) {
    final curr = context.read<CurriculumProvider>();
    final isDark = context.read<ThemeProvider>().isDarkMode;
    int tempSem = curr.selectedSemester;
    String tempRumpun = curr.selectedRumpun;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _surfaceColor(isDark),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Filter Kurikulum Informatika',
                            style: AppTheme.jakarta(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: _primaryTextColor(isDark),
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            setModalState(() {
                              tempSem = 0;
                              tempRumpun = 'Semua Rumpun';
                            });
                          },
                          child: Text(
                            'Reset',
                            style: AppTheme.jakarta(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.champagneGold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Semester Perkuliahan',
                      style: AppTheme.jakarta(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: _subTextColor(isDark),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: List.generate(8, (index) {
                        final selected = tempSem == index;
                        return ChoiceChip(
                          label: Text(index == 0 ? 'Semua' : 'Sem $index'),
                          selected: selected,
                          selectedColor: AppColors.champagneGold,
                          backgroundColor: _bgColor(isDark),
                          labelStyle: AppTheme.jakarta(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: selected
                                ? const Color(0xFF0A1428)
                                : _primaryTextColor(isDark),
                          ),
                          onSelected: (_) =>
                              setModalState(() => tempSem = index),
                        );
                      }),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Rumpun Ilmu',
                      style: AppTheme.jakarta(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: _subTextColor(isDark),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: curr.availableRumpunList.map((rumpun) {
                        final selected = tempRumpun == rumpun;
                        return ChoiceChip(
                          label: Text(rumpun),
                          selected: selected,
                          selectedColor: AppColors.champagneGold,
                          backgroundColor: _bgColor(isDark),
                          labelStyle: AppTheme.jakarta(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: selected
                                ? const Color(0xFF0A1428)
                                : _primaryTextColor(isDark),
                          ),
                          onSelected: (_) =>
                              setModalState(() => tempRumpun = rumpun),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      height: 54,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.champagneGold,
                          foregroundColor: const Color(0xFF0A1428),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: () {
                          curr.setSelectedSemester(tempSem);
                          curr.setSelectedRumpun(tempRumpun);
                          Navigator.pop(ctx);
                        },
                        child: Text(
                          'Terapkan Filter',
                          style: AppTheme.jakarta(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF0A1428),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _openVoucherAndClassSheet(BuildContext context) {
    final isDark = context.read<ThemeProvider>().isDarkMode;
    final voucherCtrl = TextEditingController();
    final classCtrl = TextEditingController();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _surfaceColor(isDark),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Aktivasi Voucher & Gabung Kelas',
                  style: AppTheme.jakarta(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: _primaryTextColor(isDark),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Kode Voucher Paket Pro',
                  style: AppTheme.jakarta(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: _subTextColor(isDark),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: voucherCtrl,
                        textCapitalization: TextCapitalization.characters,
                        style: AppTheme.mono(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: _primaryTextColor(isDark),
                        ),
                        decoration: InputDecoration(
                          hintText: 'Contoh: DEVPRO88',
                          filled: true,
                          fillColor: _bgColor(isDark),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      height: 54,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.champagneGold,
                          foregroundColor: const Color(0xFF0A1428),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () async {
                          final code = voucherCtrl.text.trim();
                          if (code.isEmpty) return;
                          final messenger = ScaffoldMessenger.of(context);
                          final auth = context.read<AuthProvider>();
                          final pkg = await auth.redeemVoucher(code);
                          if (!ctx.mounted) return;
                          Navigator.pop(ctx);
                          messenger.showSnackBar(
                            SnackBar(
                              content: Text(
                                pkg != null
                                    ? 'Paket Pro ($pkg) berhasil diaktifkan!'
                                    : 'Kode voucher tidak valid atau sudah digunakan.',
                              ),
                            ),
                          );
                        },
                        child: const Text('Klaim'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  '6-Digit Kode Kelas Dosen',
                  style: AppTheme.jakarta(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: _subTextColor(isDark),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: classCtrl,
                        textCapitalization: TextCapitalization.characters,
                        style: AppTheme.mono(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: _primaryTextColor(isDark),
                        ),
                        decoration: InputDecoration(
                          hintText: 'Contoh: TI2026',
                          filled: true,
                          fillColor: _bgColor(isDark),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      height: 54,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0F203E),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: const BorderSide(
                              color: AppColors.champagneGold,
                              width: 1.2,
                            ),
                          ),
                        ),
                        onPressed: () async {
                          final code = classCtrl.text.trim();
                          if (code.length < 4) return;
                          final messenger = ScaffoldMessenger.of(context);
                          final auth = context.read<AuthProvider>();
                          final curr = context.read<CurriculumProvider>();
                          final ok = await curr.joinClassByCode(
                            code,
                            auth.currentUser?.email ?? 'mahasiswa@ranah.id',
                            auth.currentUser?.name ?? 'Mahasiswa',
                          );
                          if (!ctx.mounted) return;
                          Navigator.pop(ctx);
                          messenger.showSnackBar(
                            SnackBar(
                              content: Text(
                                ok
                                    ? 'Berhasil bergabung ke kelas perkuliahan!'
                                    : 'Kode kelas tidak ditemukan.',
                              ),
                            ),
                          );
                        },
                        child: const Text('Gabung'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openMixedQuizDialog(BuildContext context) {
    final curr = context.read<CurriculumProvider>();
    final isDark = context.read<ThemeProvider>().isDarkMode;
    int selectedSem = 0;
    String selectedRumpun = 'Semua Rumpun';

    showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              backgroundColor: _surfaceColor(isDark),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(color: _borderColor(isDark), width: 1.2),
              ),
              title: Text(
                'Atur Kuis Campuran',
                style: AppTheme.jakarta(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: _primaryTextColor(isDark),
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<int>(
                    initialValue: selectedSem,
                    decoration: const InputDecoration(labelText: 'Semester'),
                    items: List.generate(
                      8,
                      (i) => DropdownMenuItem(
                        value: i,
                        child: Text(i == 0 ? 'Semua Semester' : 'Semester $i'),
                      ),
                    ),
                    onChanged: (val) {
                      if (val != null) setDialogState(() => selectedSem = val);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: selectedRumpun,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Rumpun Ilmu'),
                    items: curr.availableRumpunList
                        .map(
                          (r) => DropdownMenuItem(
                            value: r,
                            child: Text(
                              r,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setDialogState(() => selectedRumpun = val);
                      }
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Batal'),
                ),
                SizedBox(
                  height: 54,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.champagneGold,
                      foregroundColor: const Color(0xFF0A1428),
                    ),
                    onPressed: () {
                      final quizProv = context.read<QuizProvider>();
                      final messenger = ScaffoldMessenger.of(context);
                      final questions = quizProv.getFilteredMixedQuestions(
                        allCourses: curr.allCourses,
                        semester: selectedSem,
                        rumpunIlmu: selectedRumpun,
                        limit: 10,
                      );
                      Navigator.pop(ctx);
                      if (questions.isEmpty) {
                        messenger.showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Belum ada soal pada kombinasi filter tersebut.',
                            ),
                          ),
                        );
                        return;
                      }
                      QuizSetupDialog.show(
                        context,
                        quizTitle: 'Kuis Campuran ($selectedRumpun)',
                        courseCode: 'MIXED',
                        questions: questions,
                      );
                    },
                    child: const Text('Mulai 10 Soal'),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _openStudioAiQuizSheet(BuildContext context) {
    final isDark = context.read<ThemeProvider>().isDarkMode;
    final notesCtrl = TextEditingController();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _surfaceColor(isDark),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Studio AI Kuis dari Catatan',
                style: AppTheme.jakarta(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: _primaryTextColor(isDark),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Tempelkan rangkuman atau definisi kuliah untuk diubah menjadi soal latihan interaktif.',
                style: AppTheme.jakarta(
                  fontSize: 13,
                  color: _subTextColor(isDark),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: notesCtrl,
                maxLines: 4,
                style: AppTheme.jakarta(
                  fontSize: 13.5,
                  color: _primaryTextColor(isDark),
                ),
                decoration: InputDecoration(
                  hintText:
                      'Contoh: Binary Search adalah algoritma pencarian pada array terurut dengan kompleksitas O(log n).',
                  filled: true,
                  fillColor: _bgColor(isDark),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 54,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.champagneGold,
                    foregroundColor: const Color(0xFF0A1428),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () async {
                    final notes = notesCtrl.text.trim();
                    final messenger = ScaffoldMessenger.of(context);
                    if (notes.length < 15) {
                      messenger.showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Masukkan minimal 1 kalimat catatan kuliah (15 karakter).',
                          ),
                        ),
                      );
                      return;
                    }
                    final quizProv = context.read<QuizProvider>();
                    final generated = ApiQuizService.generateQuestionsFromNotes(
                      notes: notes,
                      courseCode: 'SBT-ALG-101',
                    );
                    await quizProv.addCustomQuestions(generated);
                    if (!ctx.mounted) return;
                    Navigator.pop(ctx);
                    if (!mounted) return;
                    QuizSetupDialog.show(
                      context,
                      quizTitle: 'Kuis AI Catatan Kuliah',
                      courseCode: 'SBT-ALG-101',
                      questions: generated,
                    );
                  },
                  icon: const Icon(Icons.auto_awesome_rounded),
                  label: Text(
                    'Generate Kuis Sekarang',
                    style: AppTheme.jakarta(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF0A1428),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  List<LearningPackageModel> _resolvePackages(CurriculumProvider curr) {
    if (curr.packages.isNotEmpty) return curr.packages;
    return [
      LearningPackageModel(
        packageCode: 'PKG-FUND-12',
        title: 'Paket Fundamental Semester 1-2',
        subtitle: 'Algoritma, Struktur Data & Basis Data',
        tier: 'Gratis',
        priceLabel: 'GRATIS',
        courseCodesCsv: 'SBT-ALG-101,SBT-ALG-102,SBT-SYS-201,SBT-RPL-201',
      ),
      LearningPackageModel(
        packageCode: 'PKG-FULLSTACK',
        title: 'Paket Fullstack Mobile & Web',
        subtitle: 'Flutter, Pemrograman Web & API',
        tier: 'Pro',
        priceLabel: 'PRO',
        courseCodesCsv: 'SBT-RPL-402,SBT-RPL-503,SBT-RPL-601',
      ),
      LearningPackageModel(
        packageCode: 'PKG-DS-AI',
        title: 'Paket Data Science & AI',
        subtitle: 'Machine Learning, Deep Learning & Big Data',
        tier: 'Pro',
        priceLabel: 'PRO',
        courseCodesCsv: 'SBT-SYS-402,SBT-MTK-501,SBT-SYS-601',
      ),
      LearningPackageModel(
        packageCode: 'PKG-CYBER',
        title: 'Paket Cyber Security',
        subtitle: 'Kriptografi, Keamanan Jaringan & Forensik',
        tier: 'Pro',
        priceLabel: 'PRO',
        courseCodesCsv: 'SBT-DSA-402,SBT-SYS-501,SBT-LIT-701',
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final themeProv = context.watch<ThemeProvider>();
    final auth = context.watch<AuthProvider>();
    final curr = context.watch<CurriculumProvider>();
    final quizProv = context.watch<QuizProvider>();

    final isDark = themeProv.isDarkMode;
    final isEasyMode = themeProv.isEasyMode;
    final userName = auth.currentUser?.name ?? 'Mahasiswa SobatTI';
    final activeCourse = _resolveActiveCourse(curr, auth);

    final totalCourses =
        curr.allCourses.isEmpty ? 42 : curr.allCourses.length;
    final completedCount = auth.completedModules.length;
    final progressRatio =
        (completedCount / totalCourses).clamp(0.0, 1.0);

    final filteredList = curr.filteredCourses;
    final featuredCourses = filteredList.take(3).toList();
    final packages = _resolvePackages(curr);
    final hasActiveFilter = curr.searchQuery.isNotEmpty ||
        curr.selectedSemester != 0 ||
        curr.selectedRumpun != 'Semua Rumpun';

    final baseMedia = MediaQuery.of(context);

    return MediaQuery(
      data: baseMedia.copyWith(
        textScaler: TextScaler.linear(isEasyMode ? 1.25 : 1.0),
      ),
      child: Scaffold(
        backgroundColor: _bgColor(isDark),
        body: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 115),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildPersonalHeader(
                  userName: userName,
                  streakDays: auth.dailyStreak,
                  isDark: isDark,
                ),
                if (!isEasyMode) ...[
                  const SizedBox(height: 16),
                  _buildSmartSearchBar(
                    isDark: isDark,
                    hasActiveFilter: hasActiveFilter,
                    onChanged: curr.setSearchQuery,
                    onFilterTap: () => _openFilterModal(context),
                  ),
                ],
                const SizedBox(height: 22),
                _HeroProgressCard(
                  courseTitle: activeCourse.courseName,
                  dailyDone: auth.dailyTargetDone.clamp(0, 3),
                  dailyGoal: 3,
                  progressRatio: progressRatio,
                  onContinueTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => CourseMadingScreen(course: activeCourse),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 22),
                if (isEasyMode) ...[
                  SizedBox(
                    height: 62,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.champagneGold,
                        foregroundColor: const Color(0xFF0A1428),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                          side: const BorderSide(
                            color: Color(0xFF0F203E),
                            width: 1.5,
                          ),
                        ),
                      ),
                      onPressed: () {
                        if (widget.onNavigateTab != null) {
                          widget.onNavigateTab!(1);
                        } else {
                          Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  CourseMadingScreen(course: activeCourse),
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.menu_book_rounded, size: 26),
                      label: Text(
                        'Baca Materi Kuliah',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.jakarta(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF0A1428),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 62,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF13233F),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                          side: const BorderSide(
                            color: AppColors.champagneGold,
                            width: 1.5,
                          ),
                        ),
                      ),
                      onPressed: () {
                        final questions =
                            quizProv.get10RandomizedQuestionsForCourse(
                          course: activeCourse,
                          allCourses: curr.allCourses,
                        );
                        QuizSetupDialog.show(
                          context,
                          quizTitle: 'Latihan Kuis ${activeCourse.courseName}',
                          courseCode: activeCourse.courseCode,
                          questions: questions,
                        );
                      },
                      icon: const Icon(
                        Icons.quiz_rounded,
                        size: 26,
                        color: AppColors.champagneGold,
                      ),
                      label: Text(
                        'Mulai Latihan Kuis',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.jakarta(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ] else ...[
                  _QuickFeatureGrid(
                    isDark: isDark,
                    surfaceColor: _surfaceColor(isDark),
                    borderColor: _borderColor(isDark),
                    primaryTextColor: _primaryTextColor(isDark),
                    subTextColor: _subTextColor(isDark),
                    shadows: _cardShadow(isDark),
                    onVoucherTap: () => _openVoucherAndClassSheet(context),
                    onMixedQuizTap: () => _openMixedQuizDialog(context),
                    onStudioAiTap: () => _openStudioAiQuizSheet(context),
                    onTimerTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => const StudyTimerScreen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 22),
                  _buildSectionHeader(
                    title: 'Paket Belajar Kurikulum',
                    actionLabel: 'Lihat Semua',
                    isDark: isDark,
                    onActionTap: () => widget.onNavigateTab?.call(2),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 156,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      clipBehavior: Clip.none,
                      itemCount: packages.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final pkg = packages[index];
                        final isUnlocked = pkg.tier == 'Gratis' ||
                            auth.unlockedPackages.contains(pkg.packageCode);
                        return _PackageCarouselCard(
                          package: pkg,
                          isUnlocked: isUnlocked,
                          isDark: isDark,
                          surfaceColor: _surfaceColor(isDark),
                          borderColor: _borderColor(isDark),
                          primaryTextColor: _primaryTextColor(isDark),
                          subTextColor: _subTextColor(isDark),
                          shadows: _cardShadow(isDark),
                          onActionTap: () {
                            if (isUnlocked) {
                              final firstCode = pkg.courseCodes.isNotEmpty
                                  ? pkg.courseCodes.first
                                  : activeCourse.courseCode;
                              final target =
                                  curr.findCourse(firstCode) ?? activeCourse;
                              Navigator.push(
                                context,
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      CourseMadingScreen(course: target),
                                ),
                              );
                            } else {
                              _openVoucherAndClassSheet(context);
                            }
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 22),
                  _buildSectionHeader(
                    title: 'Mata Kuliah Pilihan',
                    actionLabel: 'Semua ($totalCourses MK)',
                    isDark: isDark,
                    onActionTap: () => widget.onNavigateTab?.call(1),
                  ),
                  const SizedBox(height: 12),
                  if (featuredCourses.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: _surfaceColor(isDark),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: _borderColor(isDark),
                          width: 1.2,
                        ),
                      ),
                      child: Text(
                        'Tidak ada mata kuliah yang cocok dengan pencarian.',
                        style: AppTheme.jakarta(
                          fontSize: 13.5,
                          color: _subTextColor(isDark),
                        ),
                      ),
                    )
                  else
                    Column(
                      children: List.generate(featuredCourses.length, (idx) {
                        final course = featuredCourses[idx];
                        return Padding(
                          padding: EdgeInsets.only(
                            bottom: idx == featuredCourses.length - 1 ? 0 : 12,
                          ),
                          child: _CourseListTile(
                            course: course,
                            isDark: isDark,
                            surfaceColor: _surfaceColor(isDark),
                            borderColor: _borderColor(isDark),
                            primaryTextColor: _primaryTextColor(isDark),
                            shadows: _cardShadow(isDark),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      CourseMadingScreen(course: course),
                                ),
                              );
                            },
                          ),
                        );
                      }),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPersonalHeader({
    required String userName,
    required int streakDays,
    required bool isDark,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Halo, $userName',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.jakarta(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: _primaryTextColor(isDark),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Siap kuasai materi Informatika hari ini?',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.jakarta(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: _subTextColor(isDark),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFF0A1428),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.champagneGold,
              width: 1.2,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.local_fire_department_rounded,
                size: 16,
                color: Color(0xFFF59E0B),
              ),
              const SizedBox(width: 4),
              Text(
                '$streakDays Hari',
                style: AppTheme.jakarta(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.champagneGold,
            shape: BoxShape.circle,
            border: Border.all(
              color: const Color(0xFF0F203E),
              width: 1.2,
            ),
          ),
          child: Text(
            _extractInitials(userName),
            style: AppTheme.jakarta(
              fontSize: 13.5,
              fontWeight: FontWeight.w900,
              color: const Color(0xFF0A1428),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSmartSearchBar({
    required bool isDark,
    required bool hasActiveFilter,
    required ValueChanged<String> onChanged,
    required VoidCallback onFilterTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: _surfaceColor(isDark),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _borderColor(isDark), width: 1.2),
        boxShadow: _cardShadow(isDark),
      ),
      child: Row(
        children: [
          const SizedBox(width: 14),
          Icon(
            Icons.search_rounded,
            size: 20,
            color: _subTextColor(isDark),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _searchController,
              onChanged: onChanged,
              style: AppTheme.jakarta(
                fontSize: 13.5,
                color: _primaryTextColor(isDark),
              ),
              decoration: InputDecoration(
                hintText: 'Cari mata kuliah atau topik...',
                hintStyle: AppTheme.jakarta(
                  fontSize: 13.5,
                  color: _subTextColor(isDark),
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: InkWell(
              onTap: onFilterTap,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: hasActiveFilter
                      ? AppColors.champagneGold
                      : const Color(0xFF0A1428),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.tune_rounded,
                  size: 18,
                  color: hasActiveFilter
                      ? const Color(0xFF0A1428)
                      : AppColors.champagneGold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required String actionLabel,
    required bool isDark,
    required VoidCallback onActionTap,
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.jakarta(
              fontSize: 16.5,
              fontWeight: FontWeight.w800,
              color: _primaryTextColor(isDark),
            ),
          ),
        ),
        const SizedBox(width: 8),
        InkWell(
          onTap: onActionTap,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Text(
              actionLabel,
              style: AppTheme.jakarta(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: AppColors.champagneGold,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _HeroProgressCard extends StatelessWidget {
  final String courseTitle;
  final int dailyDone;
  final int dailyGoal;
  final double progressRatio;
  final VoidCallback onContinueTap;

  const _HeroProgressCard({
    required this.courseTitle,
    required this.dailyDone,
    required this.dailyGoal,
    required this.progressRatio,
    required this.onContinueTap,
  });

  @override
  Widget build(BuildContext context) {
    final percentText = '${(progressRatio * 100).round()}%';

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF0A1428),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.champagneGold,
          width: 1.5,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'PROGRES KURIKULUM',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.jakarta(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: AppColors.champagneGold,
                    letterSpacing: 0.9,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  courseTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.jakarta(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Target: $dailyDone/$dailyGoal kuis hari ini',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.jakarta(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF94A3B8),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 54,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.champagneGold,
                      foregroundColor: const Color(0xFF0A1428),
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: onContinueTap,
                    icon: const Icon(Icons.play_arrow_rounded, size: 20),
                    label: Text(
                      'Lanjut Belajar',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.jakarta(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF0A1428),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          SizedBox(
            width: 76,
            height: 76,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 76,
                  height: 76,
                  child: CircularProgressIndicator(
                    value: progressRatio,
                    strokeWidth: 7,
                    backgroundColor: const Color(0xFF13233F),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppColors.champagneGold,
                    ),
                  ),
                ),
                Text(
                  percentText,
                  style: AppTheme.jakarta(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickFeatureGrid extends StatelessWidget {
  final bool isDark;
  final Color surfaceColor;
  final Color borderColor;
  final Color primaryTextColor;
  final Color subTextColor;
  final List<BoxShadow> shadows;
  final VoidCallback onVoucherTap;
  final VoidCallback onMixedQuizTap;
  final VoidCallback onStudioAiTap;
  final VoidCallback onTimerTap;

  const _QuickFeatureGrid({
    required this.isDark,
    required this.surfaceColor,
    required this.borderColor,
    required this.primaryTextColor,
    required this.subTextColor,
    required this.shadows,
    required this.onVoucherTap,
    required this.onMixedQuizTap,
    required this.onStudioAiTap,
    required this.onTimerTap,
  });

  @override
  Widget build(BuildContext context) {
    final items = [
      _FeatureTileData(
        title: 'Voucher & Kelas',
        subtitle: 'Kode Pro & kelas',
        icon: Icons.confirmation_number_rounded,
        onTap: onVoucherTap,
      ),
      _FeatureTileData(
        title: 'Kuis Campuran',
        subtitle: 'Acak lintas MK',
        icon: Icons.shuffle_rounded,
        onTap: onMixedQuizTap,
      ),
      _FeatureTileData(
        title: 'Studio AI Kuis',
        subtitle: 'Soal dari catatan',
        icon: Icons.auto_awesome_rounded,
        onTap: onStudioAiTap,
      ),
      _FeatureTileData(
        title: 'Timer Belajar',
        subtitle: 'Pomodoro fokus',
        icon: Icons.timer_rounded,
        onTap: onTimerTap,
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12.0,
        crossAxisSpacing: 12.0,
        childAspectRatio: 1.55,
      ),
      itemBuilder: (context, index) {
        final item = items[index];
        return InkWell(
          onTap: item.onTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: surfaceColor,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: borderColor, width: 1.2),
              boxShadow: shadows,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xFF0A1428),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    item.icon,
                    size: 19,
                    color: AppColors.champagneGold,
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.jakarta(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: primaryTextColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.jakarta(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: subTextColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _FeatureTileData {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _FeatureTileData({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });
}

class _PackageCarouselCard extends StatelessWidget {
  final LearningPackageModel package;
  final bool isUnlocked;
  final bool isDark;
  final Color surfaceColor;
  final Color borderColor;
  final Color primaryTextColor;
  final Color subTextColor;
  final List<BoxShadow> shadows;
  final VoidCallback onActionTap;

  const _PackageCarouselCard({
    required this.package,
    required this.isUnlocked,
    required this.isDark,
    required this.surfaceColor,
    required this.borderColor,
    required this.primaryTextColor,
    required this.subTextColor,
    required this.shadows,
    required this.onActionTap,
  });

  @override
  Widget build(BuildContext context) {
    final isFree = package.tier == 'Gratis';

    return Container(
      width: 236,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor, width: 1.2),
        boxShadow: shadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isFree
                      ? AppColors.emeraldPass
                      : AppColors.champagneGold,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  isFree ? 'GRATIS' : 'PRO',
                  style: AppTheme.jakarta(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w900,
                    color: isFree ? Colors.white : const Color(0xFF0A1428),
                  ),
                ),
              ),
              const Spacer(),
              Icon(
                isUnlocked ? Icons.lock_open_rounded : Icons.lock_rounded,
                size: 14,
                color: isUnlocked
                    ? AppColors.emeraldPass
                    : AppColors.champagneGold,
              ),
              const SizedBox(width: 4),
              Text(
                isUnlocked ? 'Terbuka' : 'Terkunci',
                style: AppTheme.jakarta(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: isUnlocked
                      ? AppColors.emeraldPass
                      : AppColors.champagneGold,
                ),
              ),
            ],
          ),
          Text(
            package.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.jakarta(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: primaryTextColor,
              height: 1.25,
            ),
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${package.courseCodes.length} Mata Kuliah',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.jakarta(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: subTextColor,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: onActionTap,
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: isUnlocked
                        ? const Color(0xFF0A1428)
                        : AppColors.champagneGold,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    isUnlocked ? 'Buka' : 'Aktivasi',
                    style: AppTheme.jakarta(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: isUnlocked
                          ? AppColors.champagneGold
                          : const Color(0xFF0A1428),
                    ),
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

class _CourseListTile extends StatelessWidget {
  final CourseModel course;
  final bool isDark;
  final Color surfaceColor;
  final Color borderColor;
  final Color primaryTextColor;
  final List<BoxShadow> shadows;
  final VoidCallback onTap;

  const _CourseListTile({
    required this.course,
    required this.isDark,
    required this.surfaceColor,
    required this.borderColor,
    required this.primaryTextColor,
    required this.shadows,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: borderColor, width: 1.2),
          boxShadow: shadows,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0A1428),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          course.courseCode,
                          style: AppTheme.mono(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.champagneGold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.champagneGold.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Semester ${course.semester}',
                          style: AppTheme.jakarta(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: isDark
                                ? AppColors.champagneGold
                                : const Color(0xFF0F203E),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    course.courseName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.jakarta(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: primaryTextColor,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16,
              color: isDark
                  ? AppColors.champagneGold
                  : const Color(0xFF0F203E),
            ),
          ],
        ),
      ),
    );
  }
}
