import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/curriculum_provider.dart';
import '../../providers/quiz_provider.dart';
import '../../providers/theme_provider.dart';
import '../../services/api_quiz_service.dart';
import '../../widgets/neo_brutal_card.dart';
import 'course_mading_screen.dart';
import 'quiz_setup_dialog.dart';

class PackagesClassesTab extends StatefulWidget {
  const PackagesClassesTab({super.key});

  @override
  State<PackagesClassesTab> createState() => _PackagesClassesTabState();
}

class _PackagesClassesTabState extends State<PackagesClassesTab> {
  final _voucherCtrl = TextEditingController();
  final _classCodeCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String _selectedStudioCourse = 'SBT-ALG-101';

  @override
  void dispose() {
    _voucherCtrl.dispose();
    _classCodeCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _redeemVoucher() async {
    final code = _voucherCtrl.text.trim();
    if (code.isEmpty) return;
    final pkgCode = await context.read<AuthProvider>().redeemVoucher(code);
    if (!mounted) return;
    if (pkgCode != null) {
      _voucherCtrl.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Berhasil! Paket Pro ($pkgCode) kini aktif dan siap dipelajari.'),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Kode voucher tidak ditemukan atau tidak valid.')),
      );
    }
  }

  Future<void> _joinClass() async {
    final code = _classCodeCtrl.text.trim();
    if (code.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masukkan 6-digit Kode Kelas dari Dosen.')),
      );
      return;
    }
    final auth = context.read<AuthProvider>();
    final ok = await context.read<CurriculumProvider>().joinClassByCode(
          code,
          auth.currentUser?.email ?? 'mahasiswa@ranah.id',
          auth.currentUser?.name ?? 'Mahasiswa',
        );
    if (!mounted) return;
    if (ok) {
      _classCodeCtrl.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Berhasil bergabung ke kelas perkuliahan!')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kode kelas tidak ditemukan.')),
      );
    }
  }

  Future<void> _generateAiQuizFromNotes() async {
    final notes = _notesCtrl.text.trim();
    if (notes.length < 15) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Tempelkan minimal 1–2 kalimat definisi catatan kuliah (contoh: "Stack adalah struktur data LIFO.").'),
        ),
      );
      return;
    }

    final generated = ApiQuizService.generateQuestionsFromNotes(
      notes: notes,
      courseCode: _selectedStudioCourse,
    );

    await context.read<QuizProvider>().addCustomQuestions(generated);
    if (!mounted) return;
    _notesCtrl.clear();

    QuizSetupDialog.show(
      context,
      quizTitle: 'Kuis AI Catatan Kuliah ($_selectedStudioCourse)',
      courseCode: _selectedStudioCourse,
      questions: generated,
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final curr = context.watch<CurriculumProvider>();
    final isEasy = context.watch<ThemeProvider>().isEasyMode;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
        children: [
          Text(
            'Paket Kurikulum, Kelas & Studio AI',
            style: AppTheme.jakarta(fontSize: 20, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 14),

          // 1. Redeem Voucher Card
          NeoBrutalCard(
            backgroundColor: AppColors.softGold,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Aktivasi Kode Voucher Paket Pro',
                  style: AppTheme.jakarta(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.midnightNavy,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Masukkan kode voucher untuk membuka jalur pembelajaran spesialisasi Pro.',
                  style: AppTheme.jakarta(
                      fontSize: 12, color: AppColors.midnightNavy),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _voucherCtrl,
                        textCapitalization: TextCapitalization.characters,
                        style: AppTheme.mono(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.inkDark),
                        decoration: const InputDecoration(
                          hintText: 'Contoh: DEVPRO88',
                          fillColor: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      height: isEasy ? 56 : 50,
                      child: ElevatedButton(
                        onPressed: _redeemVoucher,
                        child: const Text('Redeem'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // 2. Learning Packages List
          Text(
            'Daftar Paket Belajar',
            style:
                AppTheme.jakarta(fontSize: 16.5, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          ...curr.packages.map((pkg) {
            final isUnlocked = pkg.tier == 'Gratis' ||
                auth.unlockedPackages.contains(pkg.packageCode);
            final completedInPkg = pkg.courseCodes
                .where((c) => auth.completedModules.contains(c))
                .length;

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: NeoBrutalCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 9, vertical: 4),
                          decoration: BoxDecoration(
                            color: pkg.tier == 'Pro'
                                ? AppColors.champagneGold
                                : AppColors.emeraldPass,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            pkg.tier.toUpperCase(),
                            style: AppTheme.jakarta(
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                              color: pkg.tier == 'Pro'
                                  ? AppColors.midnightNavy
                                  : Colors.white,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          'Progres: $completedInPkg/${pkg.courseCodes.length} MK',
                          style: AppTheme.mono(
                              fontSize: 12, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      pkg.title,
                      style: AppTheme.jakarta(
                          fontSize: 15.5, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      pkg.subtitle,
                      style: AppTheme.jakarta(
                          fontSize: 12.5, color: AppColors.slateMuted),
                    ),
                    const SizedBox(height: 10),
                    if (isUnlocked)
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: pkg.courseCodes.map((code) {
                          final course = curr.findCourse(code);
                          return ActionChip(
                            label: Text(
                              course != null
                                  ? '${course.courseCode} • ${course.courseName}'
                                  : code,
                              style: AppTheme.jakarta(
                                  fontSize: 11.5, fontWeight: FontWeight.w700),
                            ),
                            onPressed: course == null
                                ? null
                                : () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            CourseMadingScreen(course: course),
                                      ),
                                    );
                                  },
                          );
                        }).toList(),
                      )
                    else
                      Row(
                        children: [
                          const Icon(Icons.lock_rounded,
                              size: 16, color: AppColors.amberTag),
                          const SizedBox(width: 6),
                          Text(
                            'Masukkan kode voucher di atas untuk membuka paket ini.',
                            style: AppTheme.jakarta(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.amberTag,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 18),

          // 3. Join Class via 6-digit Code
          Text(
            'Kelas Perkuliahan & Bootcamp',
            style:
                AppTheme.jakarta(fontSize: 16.5, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          NeoBrutalCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Gabung Kelas (6-Digit Kode Kelas)',
                  style: AppTheme.jakarta(
                      fontSize: 14.5, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _classCodeCtrl,
                        textCapitalization: TextCapitalization.characters,
                        style: AppTheme.mono(
                            fontSize: 14, fontWeight: FontWeight.w700),
                        decoration: const InputDecoration(
                          hintText: 'Contoh: INF101',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      height: isEasy ? 56 : 50,
                      child: ElevatedButton(
                        onPressed: _joinClass,
                        child: const Text('Gabung'),
                      ),
                    ),
                  ],
                ),
                if (curr.joinedClasses.isNotEmpty) ...[
                  const Divider(height: 22),
                  ...curr.joinedClasses.map((cls) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.midnightNavy,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            cls.classCode,
                            style: AppTheme.mono(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.champagneGold,
                            ),
                          ),
                        ),
                        title: Text(cls.className,
                            style: AppTheme.jakarta(
                                fontSize: 13.5, fontWeight: FontWeight.w800)),
                        subtitle: Text(
                            '${cls.lecturerName} • ${cls.courseCode}',
                            style: AppTheme.jakarta(fontSize: 12)),
                      )),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),

          // 4. AI Quiz Studio (Convert Lecture Notes to Multiple Choice Questions)
          Text(
            'Studio Buat Kuis Mandiri & AI Generator',
            style:
                AppTheme.jakarta(fontSize: 16.5, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          NeoBrutalCard(
            backgroundColor: AppColors.midnightNavy,
            borderColor: AppColors.champagneGold,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(Icons.auto_awesome_rounded,
                        color: AppColors.champagneGold),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Konversi Catatan Kuliah Jadi Soal Otomatis',
                        style: AppTheme.jakarta(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Tempelkan ringkasan catatan kuliah Anda (berjalan online maupun offline).',
                  style: AppTheme.jakarta(fontSize: 12, color: Colors.white70),
                ),
                const SizedBox(height: 12),
                if (curr.allCourses.isNotEmpty)
                  DropdownButtonFormField<String>(
                    initialValue: _selectedStudioCourse,
                    dropdownColor: Colors.white,
                    style: const TextStyle(color: AppColors.inkDark),
                    decoration: const InputDecoration(
                      fillColor: Colors.white,
                      labelText: 'Ikatkan ke Kode Mata Kuliah',
                    ),
                    items: curr.allCourses
                        .map((c) => DropdownMenuItem(
                              value: c.courseCode,
                              child: Text(
                                '${c.courseCode} - ${c.courseName}',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _selectedStudioCourse = v);
                    },
                  ),
                const SizedBox(height: 10),
                TextField(
                  controller: _notesCtrl,
                  maxLines: 3,
                  style: const TextStyle(color: AppColors.inkDark),
                  decoration: const InputDecoration(
                    fillColor: Colors.white,
                    hintText:
                        'Contoh: Enkripsi adalah proses mengamankan data menggunakan kunci kriptografi. Firewall adalah sistem pengaman lalu lintas jaringan.',
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: isEasy ? 56 : 50,
                  child: ElevatedButton.icon(
                    onPressed: _generateAiQuizFromNotes,
                    icon: const Icon(Icons.bolt_rounded),
                    label: const Text('Generate Soal & Latihan Sekarang'),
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
