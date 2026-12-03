import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../models/app_models.dart';
import '../../providers/auth_provider.dart';
import '../../providers/curriculum_provider.dart';
import '../../providers/quiz_provider.dart';
import 'course_mading_screen.dart';
import 'rumpun_courses_screen.dart';
import 'quiz_setup_dialog.dart';
import 'study_timer_screen.dart';
import 'thesis_analytics_screen.dart';

class HomeTab extends StatelessWidget {
  final void Function(String? rumpun)? onOpenMadingGroup;
  final void Function(int tabIndex)? onSelectTab;

  const HomeTab({
    super.key,
    this.onOpenMadingGroup,
    this.onSelectTab,
  });

  void _openQuickQuizPicker(BuildContext context, {String? initialRumpun}) {
    final curr = context.read<CurriculumProvider>();
    final quizProv = context.read<QuizProvider>();

    String chosenRumpun = initialRumpun ?? 'Pemrograman & Algoritma';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Mulai Latihan Kuis Terstruktur',
                    style: AppTheme.jakarta(
                        fontSize: 18, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Pilih Bidang Mata Kuliah untuk mengerjakan 10 soal acak terkurasi.',
                    style: AppTheme.jakarta(
                        fontSize: 13, color: AppColors.slateMuted),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: chosenRumpun,
                    decoration:
                        const InputDecoration(labelText: 'Pilih Bidang Ilmu'),
                    items: curr.availableRumpunList
                        .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                        .toList(),
                    onChanged: (v) => setModalState(
                        () => chosenRumpun = v ?? 'Semua Rumpun'),
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton.icon(
                    onPressed: () {
                      final questions = quizProv.getFilteredMixedQuestions(
                        allCourses: curr.allCourses,
                        rumpunIlmu: chosenRumpun,
                        limit: 10,
                      );
                      Navigator.pop(ctx);
                      if (questions.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                                'Belum ada soal pada filter ini. Coba pilihan lain.'),
                          ),
                        );
                        return;
                      }
                      final label = chosenRumpun != 'Semua Rumpun'
                          ? 'Kuis $chosenRumpun'
                          : 'Kuis Semua Mata Kuliah';
                      QuizSetupDialog.show(
                        context,
                        quizTitle: label,
                        courseCode: 'SOBATTI-QUIZ',
                        questions: questions,
                      );
                    },
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Mulai Kuis (10 Soal Acak)'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _openSearchSheet(BuildContext context) {
    final curr = context.read<CurriculumProvider>();
    String query = '';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final results = curr.allCourses.where((c) {
              if (query.trim().isEmpty) return true;
              final q = query.toLowerCase();
              return c.courseName.toLowerCase().contains(q) ||
                  c.rumpunIlmu.toLowerCase().contains(q) ||
                  c.description.toLowerCase().contains(q);
            }).take(14).toList();

            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: SizedBox(
                height: MediaQuery.of(ctx).size.height * 0.68,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Cari Mata Kuliah, Materi, atau Kuis',
                      style: AppTheme.jakarta(
                          fontSize: 17, fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      autofocus: true,
                      onChanged: (v) => setModalState(() => query = v),
                      decoration: const InputDecoration(
                        hintText: 'Ketik nama mata kuliah atau topik...',
                        prefixIcon: Icon(Icons.search_rounded),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: ListView.separated(
                        itemCount: results.length,
                        separatorBuilder: (_, __) => const Divider(height: 12),
                        itemBuilder: (_, idx) {
                          final course = results[idx];
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: AppColors.midnightNavy,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.menu_book_rounded,
                                color: AppColors.champagneGold,
                                size: 20,
                              ),
                            ),
                            title: Text(
                              course.courseName,
                              style: AppTheme.jakarta(
                                  fontSize: 13.5, fontWeight: FontWeight.w800),
                            ),
                            subtitle: Text(
                              '${course.rumpunIlmu} • Rangkuman & 10 Soal',
                              style: AppTheme.jakarta(
                                  fontSize: 11.5, color: AppColors.slateMuted),
                            ),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () {
                              Navigator.pop(ctx);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      CourseMadingScreen(course: course),
                                ),
                              );
                            },
                          );
                        },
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

  List<_RumpunHighlight> _buildRumpunCards(List<CourseModel> allCourses) {
    final specs = [
      (
        'Pemrograman & Algoritma',
        'Pemrograman',
        Icons.code_rounded,
        const Color(0xFF0F203E),
        Colors.white,
      ),
      (
        'Sistem & Jaringan',
        'Sistem Komputer',
        Icons.memory_rounded,
        const Color(0xFF60A5FA),
        const Color(0xFF0F203E),
      ),
      (
        'Keamanan Siber',
        'Keamanan Siber',
        Icons.lock_rounded,
        const Color(0xFFFCD34D),
        const Color(0xFF0F203E),
      ),
      (
        'Data Science & AI',
        'Data & AI',
        Icons.hub_rounded,
        const Color(0xFFC084FC),
        const Color(0xFF0F203E),
      ),
      (
        'Rekayasa Perangkat Lunak',
        'Rekayasa RPL',
        Icons.layers_rounded,
        const Color(0xFF34D399),
        const Color(0xFF0F203E),
      ),
      (
        'Matematika & Komputasi',
        'Komputasi',
        Icons.functions_rounded,
        const Color(0xFF1D4ED8),
        Colors.white,
      ),
      (
        'Literasi & Umum',
        'Literasi Digital',
        Icons.menu_book_rounded,
        const Color(0xFFD4AF37),
        const Color(0xFF0F203E),
      ),
    ];

    return specs.map((item) {
      final count = allCourses.where((c) => c.rumpunIlmu == item.$1).length;
      return _RumpunHighlight(
        fullRumpun: item.$1,
        shortTitle: item.$2,
        courseCount: count,
        icon: item.$3,
        circleBg: item.$4,
        iconColor: item.$5,
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final curr = context.watch<CurriculumProvider>();
    final quizProv = context.watch<QuizProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final userName = auth.currentUser?.name ?? 'Mahasiswa';
    final initial = userName.isNotEmpty ? userName[0].toUpperCase() : 'M';
    final doneCount = auth.completedModules.length;
    final level = 1 + (doneCount ~/ 3);
    final xp = doneCount * 50 + quizProv.history.length * 25;
    final stars = doneCount;

    final cardSurface = isDark ? AppColors.cyberCard : Colors.white;
    final subtleBorder = isDark ? AppColors.cyberBorder : const Color(0xFFE6E2D6);

    void openSubjectGroup(String rumpunKey, String title, IconData icon) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => RumpunCoursesScreen(
            rumpunTitle: rumpunKey,
            displayTitle: title,
            headerIcon: icon,
          ),
        ),
      );
    }

    final shortcuts = [
      _MenuShortcut(
        label: 'Algoritma &\nCoding',
        icon: Icons.code_rounded,
        bgColor: const Color(0xFFE7EEF8),
        iconColor: AppColors.midnightNavy,
        onTap: () => openSubjectGroup(
          'Pemrograman & Algoritma',
          'Pemrograman & Algoritma',
          Icons.code_rounded,
        ),
      ),
      _MenuShortcut(
        label: 'Matematika\nKomputasi',
        icon: Icons.functions_rounded,
        bgColor: const Color(0xFFE7EEF8),
        iconColor: AppColors.midnightNavy,
        onTap: () => openSubjectGroup(
          'Matematika & Komputasi',
          'Matematika & Komputasi',
          Icons.functions_rounded,
        ),
      ),
      _MenuShortcut(
        label: 'Sistem &\nJaringan',
        icon: Icons.memory_rounded,
        bgColor: const Color(0xFFFBF0D1),
        iconColor: AppColors.midnightNavy,
        onTap: () => openSubjectGroup(
          'Sistem & Jaringan',
          'Sistem & Jaringan',
          Icons.memory_rounded,
        ),
      ),
      _MenuShortcut(
        label: 'Rekayasa\nRPL',
        icon: Icons.layers_rounded,
        bgColor: const Color(0xFFFBF0D1),
        iconColor: const Color(0xFFB45309),
        onTap: () => openSubjectGroup(
          'Rekayasa Perangkat Lunak',
          'Rekayasa Perangkat Lunak',
          Icons.layers_rounded,
        ),
      ),
      _MenuShortcut(
        label: 'Data Science\n& AI',
        icon: Icons.hub_rounded,
        bgColor: const Color(0xFFE7EEF8),
        iconColor: AppColors.midnightNavy,
        onTap: () => openSubjectGroup(
          'Data Science & AI',
          'Data Science & AI',
          Icons.hub_rounded,
        ),
      ),
      _MenuShortcut(
        label: 'Keamanan\nSiber',
        icon: Icons.lock_rounded,
        bgColor: const Color(0xFFECE9FA),
        iconColor: AppColors.midnightNavy,
        onTap: () => openSubjectGroup(
          'Keamanan Siber',
          'Keamanan Siber',
          Icons.lock_rounded,
        ),
      ),
      _MenuShortcut(
        label: 'Literasi &\nUmum',
        icon: Icons.auto_stories_rounded,
        bgColor: const Color(0xFFFBF0D1),
        iconColor: const Color(0xFFD97706),
        onTap: () => openSubjectGroup(
          'Literasi & Umum',
          'Literasi & Umum',
          Icons.auto_stories_rounded,
        ),
      ),
      _MenuShortcut(
        label: 'Semua\nMata Kuliah',
        icon: Icons.grid_view_rounded,
        bgColor: const Color(0xFFE7EEF8),
        iconColor: AppColors.midnightNavy,
        onTap: () => openSubjectGroup(
          'Semua Rumpun',
          'Semua Mata Kuliah',
          Icons.grid_view_rounded,
        ),
      ),
    ];

    final rumpunCards = _buildRumpunCards(curr.allCourses);

    return RefreshIndicator(
      onRefresh: () async {
        await curr.loadCurriculumData(userEmail: auth.currentUser?.email ?? '');
        await quizProv.loadQuestionsAndHistory(
            userEmail: auth.currentUser?.email ?? '');
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Clean Navy & Gold Header + Overlapping Search Pill (No Semester / Class Code clutter)
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  padding: EdgeInsets.fromLTRB(
                    18,
                    MediaQuery.of(context).padding.top + 12,
                    18,
                    42,
                  ),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF1A2B49),
                        Color(0xFF0F203E),
                        Color(0xFF2B3548),
                      ],
                    ),
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(26),
                    ),
                  ),
                  child: Row(
                    children: [
                      // Initial Avatar Circle
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAF0F8),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.champagneGold,
                            width: 1.5,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          initial,
                          style: AppTheme.jakarta(
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                            color: AppColors.cobaltTag,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Greeting + Level
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Halo, $userName',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTheme.jakarta(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Level $level • Eksplorasi Mata Kuliah',
                              style: AppTheme.jakarta(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.champagneGold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // XP & Star Badges
                      _statBadge(
                        bg: const Color(0xFF22C55E),
                        label: 'XP',
                        value: '$xp',
                      ),
                      const SizedBox(width: 10),
                      _statBadge(
                        bg: const Color(0xFFF59E0B),
                        icon: Icons.star_rounded,
                        value: '$stars',
                      ),
                    ],
                  ),
                ),

                // Overlapping Pill Search Bar
                Positioned(
                  left: 18,
                  right: 18,
                  bottom: -23,
                  child: Material(
                    color: cardSurface,
                    elevation: 3,
                    shadowColor: Colors.black.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(26),
                    child: InkWell(
                      onTap: () => _openSearchSheet(context),
                      borderRadius: BorderRadius.circular(26),
                      child: Container(
                        height: 46,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(26),
                          border: Border.all(color: subtleBorder, width: 1.1),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.search_rounded,
                              size: 22,
                              color: isDark
                                  ? AppColors.champagneGold
                                  : AppColors.midnightNavy,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Cari Mata Kuliah, Materi, atau Kuis...',
                                style: AppTheme.jakarta(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.slateMuted,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 34),

            // 2. Compact, Proportional Main Brand Card + 8 Subject Boxes (Zero Overflow!)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 15, 16, 16),
                decoration: BoxDecoration(
                  color: cardSurface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: subtleBorder, width: 1.1),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          flex: 6,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: RichText(
                                  maxLines: 1,
                                  text: TextSpan(
                                    children: [
                                      TextSpan(
                                        text: 'Sobat',
                                        style: AppTheme.jakarta(
                                          fontSize: 21,
                                          fontWeight: FontWeight.w900,
                                          color: isDark
                                              ? Colors.white
                                              : AppColors.midnightNavy,
                                        ),
                                      ),
                                      TextSpan(
                                        text: 'TI',
                                        style: AppTheme.jakarta(
                                          fontSize: 21,
                                          fontWeight: FontWeight.w900,
                                          color: AppColors.champagneGold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Mading Materi & Kuis Terstruktur',
                                style: AppTheme.jakarta(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: isDark
                                      ? Colors.white70
                                      : AppColors.slateMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 4,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                'Belajar Lebih Mudah,\nKuasai Informatika!',
                                textAlign: TextAlign.right,
                                style: AppTheme.jakarta(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  color: isDark
                                      ? Colors.white
                                      : AppColors.midnightNavy,
                                  height: 1.2,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Container(
                                width: 68,
                                height: 2.5,
                                decoration: BoxDecoration(
                                  color: AppColors.champagneGold,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Row 1 (4 Subject Boxes)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: shortcuts
                          .sublist(0, 4)
                          .map((item) => Expanded(
                                child: _buildShortcutTile(item, isDark),
                              ))
                          .toList(),
                    ),
                    const SizedBox(height: 12),

                    // Row 2 (4 Subject Boxes)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: shortcuts
                          .sublist(4, 8)
                          .map((item) => Expanded(
                                child: _buildShortcutTile(item, isDark),
                              ))
                          .toList(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            // 3. Two Horizontal Action Pill Cards (Bank Soal & Laporan Belajar BARU)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                children: [
                  Expanded(
                    child: _featurePillCard(
                      surface: cardSurface,
                      borderColor: subtleBorder,
                      iconBg: const Color(0xFFE7EEF8),
                      icon: Icons.menu_book_rounded,
                      iconColor: AppColors.midnightNavy,
                      title: 'Bank Soal &\nPembahasan',
                      isDark: isDark,
                      onTap: () => _openQuickQuizPicker(context),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _featurePillCard(
                      surface: cardSurface,
                      borderColor: subtleBorder,
                      iconBg: const Color(0xFFFBF0D1),
                      icon: Icons.campaign_rounded,
                      iconColor: const Color(0xFFF59E0B),
                      title: 'Laporan Belajar',
                      badgeText: 'BARU',
                      isDark: isDark,
                      onTap: () => onSelectTab?.call(2),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Banner Analitik Psikometri, FSRS & DAG
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
              child: InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ThesisAnalyticsScreen(),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0F203E), Color(0xFF1E3A5F)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: AppColors.champagneGold, width: 1.4),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color:
                              AppColors.champagneGold.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: const Icon(
                          Icons.radar_rounded,
                          color: AppColors.champagneGold,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Analitik Psikometri IRT, BKT & FSRS',
                              style: AppTheme.jakarta(
                                fontSize: 14,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Radar penguasaan 7 rumpun, jadwal remedial FSRS & cek SHA-256',
                              style: AppTheme.jakarta(
                                fontSize: 11.5,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 16,
                        color: AppColors.champagneGold,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Banner Laboratorium UI Micro-interactions 60fps
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const StudyTimerScreen(),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.midnightNavy,
                    borderRadius: BorderRadius.circular(20),
                    border:
                        Border.all(color: AppColors.champagneGold, width: 1.4),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.champagneGold.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.touch_app_rounded,
                          color: AppColors.champagneGold,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Lab UI Micro-interactions',
                              style: AppTheme.jakarta(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Uji 7 animasi 60fps pure Flutter + lihat kode sumbernya',
                              style: AppTheme.jakarta(
                                fontSize: 11.5,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 16,
                        color: AppColors.champagneGold,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),

            // 4. Pilihan Belajar Terbaik + Lihat Semua -> (Full-height, clean & complete)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                children: [
                  Container(
                    width: 4,
                    height: 18,
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.champagneGold
                          : AppColors.midnightNavy,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Pilihan Belajar Terbaik',
                      style: AppTheme.jakarta(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w900,
                        color: isDark ? Colors.white : AppColors.midnightNavy,
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      openSubjectGroup(
                        'Semua Rumpun',
                        'Semua Mata Kuliah',
                        Icons.grid_view_rounded,
                      );
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Lihat Semua',
                            style: AppTheme.jakarta(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFFD97706),
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.arrow_forward_rounded,
                            size: 16,
                            color: Color(0xFFD97706),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Full-Height Horizontal Learning Track Cards
            SizedBox(
              height: 176,
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(18, 2, 18, 6),
                scrollDirection: Axis.horizontal,
                itemCount: rumpunCards.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, idx) {
                  final item = rumpunCards[idx];
                  return InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => RumpunCoursesScreen(
                            rumpunTitle: item.fullRumpun,
                            displayTitle: item.fullRumpun,
                            headerIcon: item.icon,
                          ),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      width: 146,
                      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
                      decoration: BoxDecoration(
                        color: cardSurface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: subtleBorder, width: 1.1),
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
                          Center(
                            child: Container(
                              width: 54,
                              height: 54,
                              decoration: BoxDecoration(
                                color: item.circleBg,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                item.icon,
                                color: item.iconColor,
                                size: 26,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            item.shortTitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.jakarta(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: isDark
                                  ? Colors.white
                                  : AppColors.midnightNavy,
                              height: 1.2,
                            ),
                          ),
                          const Spacer(),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${item.courseCount} Mata Kuliah',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTheme.jakarta(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.slateMuted,
                                  ),
                                ),
                              ),
                              Container(
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: const Color(0xFFF3D078),
                                    width: 1.3,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.chevron_right_rounded,
                                  size: 16,
                                  color: Color(0xFFD97706),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShortcutTile(_MenuShortcut item, bool isDark) {
    return InkWell(
      onTap: item.onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: item.bgColor,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(
                item.icon,
                size: 25,
                color: item.iconColor,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              item.label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.jakarta(
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                height: 1.15,
                color: isDark ? Colors.white : AppColors.inkDark,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statBadge({
    required Color bg,
    String? label,
    IconData? icon,
    required String value,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: bg,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: label != null
              ? Text(
                  label,
                  style: AppTheme.jakarta(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                )
              : Icon(icon, size: 15, color: Colors.white),
        ),
        const SizedBox(width: 5),
        Text(
          value,
          style: AppTheme.mono(
            fontSize: 13.5,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _featurePillCard({
    required Color surface,
    required Color borderColor,
    required Color iconBg,
    required IconData icon,
    required Color iconColor,
    required String title,
    String? badgeText,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: borderColor, width: 1.1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: iconBg,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 19),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.jakarta(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: isDark ? Colors.white : AppColors.midnightNavy,
                      height: 1.2,
                    ),
                  ),
                  if (badgeText != null) ...[
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDC2626),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        badgeText,
                        style: AppTheme.jakarta(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: isDark ? Colors.white70 : AppColors.midnightNavy,
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuShortcut {
  final String label;
  final IconData icon;
  final Color bgColor;
  final Color iconColor;
  final VoidCallback onTap;

  const _MenuShortcut({
    required this.label,
    required this.icon,
    required this.bgColor,
    required this.iconColor,
    required this.onTap,
  });
}

class _RumpunHighlight {
  final String fullRumpun;
  final String shortTitle;
  final int courseCount;
  final IconData icon;
  final Color circleBg;
  final Color iconColor;

  const _RumpunHighlight({
    required this.fullRumpun,
    required this.shortTitle,
    required this.courseCount,
    required this.icon,
    required this.circleBg,
    required this.iconColor,
  });
}
