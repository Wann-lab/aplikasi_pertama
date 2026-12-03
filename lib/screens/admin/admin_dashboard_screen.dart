import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/app_constants.dart';
import '../../core/app_theme.dart';
import '../../models/app_models.dart';
import '../../providers/admin_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/curriculum_provider.dart';
import '../../widgets/neo_brutal_card.dart';
import 'admin_ui_showcase_tab.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _tabIndex = 0;
  String _bankSearchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CurriculumProvider>().loadCurriculumData();
      context.read<AdminProvider>().loadAdminDashboard();
    });
  }

  String _safeCourseCode(List<CourseModel> courses, String preferred) {
    if (courses.isEmpty) return preferred;
    if (courses.any((c) => c.courseCode == preferred)) return preferred;
    return courses.first.courseCode;
  }

  void _showCreateClassDialog() {
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final courses = context.read<CurriculumProvider>().allCourses;
    String selectedCourse = _safeCourseCode(courses, 'SBT-ALG-101');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Buat Kelompok Belajar Baru'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                    labelText: 'Nama Kelompok Belajar'),
              ),
              const SizedBox(height: 12),
              if (courses.isNotEmpty)
                DropdownButtonFormField<String>(
                  initialValue: selectedCourse,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Mata Kuliah'),
                  items: courses
                      .map((c) => DropdownMenuItem(
                            value: c.courseCode,
                            child: Text(c.courseName),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) selectedCourse = v;
                  },
                ),
              const SizedBox(height: 12),
              TextField(
                controller: descCtrl,
                decoration:
                    const InputDecoration(labelText: 'Deskripsi Singkat Kelas'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              if (nameCtrl.text.trim().isEmpty) return;
              final lecturer =
                  context.read<AuthProvider>().currentAdmin?.name ?? 'Administrator SobatTI';
              await context.read<AdminProvider>().createClass(
                    className: nameCtrl.text.trim(),
                    courseCode: selectedCourse,
                    lecturerName: lecturer,
                    description: descCtrl.text.trim(),
                  );
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Simpan & Generate Kode'),
          ),
        ],
      ),
    );
  }

  void _showClassMembersSheet(ClassModel cls) async {
    final members =
        await context.read<AdminProvider>().fetchMembers(cls.classCode);
    if (!mounted) return;
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Rekap Nilai: ${cls.className}',
              style:
                  AppTheme.jakarta(fontSize: 17, fontWeight: FontWeight.w800),
            ),
            Text(
              'Total Anggota: ${members.length}',
              style: AppTheme.mono(fontSize: 12.5, color: AppColors.slateMuted),
            ),
            const Divider(height: 20),
            if (members.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text('Belum ada peserta terdaftar pada sesi ini.'),
              )
            else
              ...members.map((m) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(m.userName,
                        style: AppTheme.jakarta(fontWeight: FontWeight.w700)),
                    subtitle: Text(m.userEmail),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.midnightNavy,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Skor: ${m.latestScore}',
                        style: AppTheme.mono(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: AppColors.champagneGold,
                        ),
                      ),
                    ),
                  )),
          ],
        ),
      ),
    );
  }

  void _confirmDeleteQuestion(AdminProvider adminProv, QuestionModel q) {
    if (q.id == null) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Soal Kuis?'),
        content: Text(
          'Soal "${q.questionText}" akan dihapus permanen dari bank soal.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.crimsonFail,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              await adminProv.deleteQuestion(q.id!);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  void _showAddQuestionDialog({
    QuestionModel? existing,
    String? presetCourseCode,
  }) {
    final qCtrl = TextEditingController(text: existing?.questionText ?? '');
    final codeCtrl = TextEditingController(text: existing?.codeBlock ?? '');
    final aCtrl = TextEditingController(text: existing?.optionA ?? '');
    final bCtrl = TextEditingController(text: existing?.optionB ?? '');
    final cCtrl = TextEditingController(text: existing?.optionC ?? '');
    final dCtrl = TextEditingController(text: existing?.optionD ?? '');
    final expCtrl = TextEditingController(text: existing?.explanation ?? '');

    final courses = context.read<CurriculumProvider>().allCourses;
    String selectedCourse = _safeCourseCode(
      courses,
      existing?.courseCode ?? presetCourseCode ?? 'SBT-ALG-101',
    );
    String selectedType = existing?.questionType ?? 'Konsep';
    String selectedDiff = existing?.difficulty ?? 'Dasar';
    String correctOpt = existing?.correctOption ?? 'A';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          title: Text(existing == null
              ? 'Tambah Soal Terkurasi'
              : 'Sunting & Publikasikan Soal'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (courses.isNotEmpty)
                  DropdownButtonFormField<String>(
                    initialValue: selectedCourse,
                    isExpanded: true,
                    decoration:
                        const InputDecoration(labelText: 'Mata Kuliah'),
                    items: courses
                        .map((c) => DropdownMenuItem(
                              value: c.courseCode,
                              child: Text(c.courseName),
                            ))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setDlg(() => selectedCourse = v);
                    },
                  ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: selectedType,
                        decoration:
                            const InputDecoration(labelText: 'Tipe Soal'),
                        items: const [
                          DropdownMenuItem(
                              value: 'Konsep', child: Text('Konsep')),
                          DropdownMenuItem(
                              value: 'Code Tracing',
                              child: Text('Code Tracing')),
                          DropdownMenuItem(
                              value: 'Studi Kasus', child: Text('Studi Kasus')),
                        ],
                        onChanged: (v) {
                          if (v != null) setDlg(() => selectedType = v);
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: selectedDiff,
                        decoration: const InputDecoration(labelText: 'Level'),
                        items: AppConstants.difficultyLevels
                            .map((d) =>
                                DropdownMenuItem(value: d, child: Text(d)))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setDlg(() => selectedDiff = v);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: qCtrl,
                  maxLines: 2,
                  decoration:
                      const InputDecoration(labelText: 'Pertanyaan Soal'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: codeCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                      labelText: 'Blok Kode Program (Opsional)'),
                ),
                const SizedBox(height: 10),
                TextField(
                    controller: aCtrl,
                    decoration: const InputDecoration(labelText: 'Pilihan A')),
                const SizedBox(height: 8),
                TextField(
                    controller: bCtrl,
                    decoration: const InputDecoration(labelText: 'Pilihan B')),
                const SizedBox(height: 8),
                TextField(
                    controller: cCtrl,
                    decoration: const InputDecoration(labelText: 'Pilihan C')),
                const SizedBox(height: 8),
                TextField(
                    controller: dCtrl,
                    decoration: const InputDecoration(labelText: 'Pilihan D')),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: correctOpt,
                  decoration: const InputDecoration(labelText: 'Kunci Jawaban'),
                  items: ['A', 'B', 'C', 'D']
                      .map((l) =>
                          DropdownMenuItem(value: l, child: Text('Opsi $l')))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setDlg(() => correctOpt = v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: expCtrl,
                  maxLines: 2,
                  decoration:
                      const InputDecoration(labelText: 'Pembahasan Detail'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Batal')),
            ElevatedButton(
              onPressed: () async {
                if (qCtrl.text.trim().isEmpty) return;
                await context.read<AdminProvider>().saveQuestion(
                      QuestionModel(
                        id: existing?.id,
                        courseCode: selectedCourse,
                        questionType: selectedType,
                        difficulty: selectedDiff,
                        questionText: qCtrl.text.trim(),
                        codeBlock: codeCtrl.text.trim(),
                        optionA: aCtrl.text.trim(),
                        optionB: bCtrl.text.trim(),
                        optionC: cCtrl.text.trim(),
                        optionD: dCtrl.text.trim(),
                        correctOption: correctOpt,
                        explanation: expCtrl.text.trim(),
                        isPublished: 1,
                      ),
                    );
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Simpan & Rilis'),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddOrEditCourseDialog({CourseModel? existing}) {
    final curr = context.read<CurriculumProvider>();
    final categories = curr.rumpunCategories;
    final codeCtrl = TextEditingController(text: existing?.courseCode ?? '');
    final nameCtrl = TextEditingController(text: existing?.courseName ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    final ytCtrl = TextEditingController(text: existing?.youtubeUrl ?? '');
    final newRumpunCtrl = TextEditingController();

    bool createNewRumpun = categories.isEmpty;
    String selectedRumpun = existing != null
        ? existing.rumpunIlmu
        : (categories.isNotEmpty
            ? categories.first
            : 'Pemrograman & Algoritma');
    int selectedSemester = existing?.semester ?? 1;
    String? errorMsg;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          title: Text(existing == null
              ? 'Tambah Judul Besar & Mata Kuliah'
              : 'Sunting Mata Kuliah & Link YouTube'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (errorMsg != null) ...[
                  Container(
                    padding: const EdgeInsets.all(10),
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEE2E2),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.crimsonFail),
                    ),
                    child: Text(
                      errorMsg!,
                      style: AppTheme.jakarta(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF991B1B),
                      ),
                    ),
                  ),
                ],
                Row(
                  children: [
                    Expanded(
                      child: ChoiceChip(
                        label: const Text('Judul Besar Ada'),
                        selected: !createNewRumpun,
                        onSelected: categories.isEmpty
                            ? null
                            : (_) => setDlg(() => createNewRumpun = false),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ChoiceChip(
                        label: const Text('+ Judul Besar Baru'),
                        selected: createNewRumpun,
                        onSelected: (_) =>
                            setDlg(() => createNewRumpun = true),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (createNewRumpun)
                  TextField(
                    controller: newRumpunCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Nama Judul Besar (Bidang Ilmu Baru)',
                      hintText: 'Contoh: Cloud & DevOps / IoT',
                      prefixIcon: Icon(Icons.category_rounded),
                    ),
                  )
                else
                  DropdownButtonFormField<String>(
                    initialValue: categories.contains(selectedRumpun)
                        ? selectedRumpun
                        : categories.first,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Judul Besar (Rumpun Ilmu)',
                      prefixIcon: Icon(Icons.folder_special_rounded),
                    ),
                    items: categories
                        .map((r) => DropdownMenuItem(
                              value: r,
                              child: Text(r),
                            ))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setDlg(() => selectedRumpun = v);
                    },
                  ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: TextField(
                        controller: codeCtrl,
                        textCapitalization: TextCapitalization.characters,
                        decoration: const InputDecoration(
                          labelText: 'Kode Modul / MK',
                          hintText: 'SBT-RPL-801',
                          helperText: 'Aturan: SBT-<RUMPUN>-<SEM><URUT>',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: DropdownButtonFormField<int>(
                        initialValue: selectedSemester,
                        decoration:
                            const InputDecoration(labelText: 'Semester'),
                        items: List.generate(
                          8,
                          (i) => DropdownMenuItem(
                            value: i + 1,
                            child: Text('Sem ${i + 1}'),
                          ),
                        ),
                        onChanged: (v) {
                          if (v != null) setDlg(() => selectedSemester = v);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nama Mata Kuliah',
                    hintText: 'Contoh: Arsitektur Cloud & Kubernetes',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: descCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Deskripsi Singkat Mata Kuliah',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: ytCtrl,
                  keyboardType: TextInputType.url,
                  decoration: const InputDecoration(
                    labelText: 'Link Video YouTube Utama (Opsional)',
                    hintText: 'https://www.youtube.com/watch?v=...',
                    prefixIcon: Icon(Icons.ondemand_video_rounded),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            ElevatedButton(
              onPressed: () async {
                final finalRumpun = createNewRumpun
                    ? newRumpunCtrl.text.trim()
                    : selectedRumpun.trim();
                final finalCode = codeCtrl.text.trim().toUpperCase();
                final finalName = nameCtrl.text.trim();
                final ytUrl = ytCtrl.text.trim();

                if (finalRumpun.isEmpty ||
                    finalCode.isEmpty ||
                    finalName.isEmpty) {
                  setDlg(() {
                    errorMsg =
                        'Judul Besar, Kode MK, dan Nama Mata Kuliah wajib diisi.';
                  });
                  return;
                }
                if (ytUrl.isNotEmpty &&
                    !ytUrl.startsWith('http://') &&
                    !ytUrl.startsWith('https://')) {
                  setDlg(() {
                    errorMsg =
                        'Link YouTube harus diawali https:// (atau kosongkan).';
                  });
                  return;
                }

                final adminProv = context.read<AdminProvider>();
                final curriculumProv = context.read<CurriculumProvider>();
                final ok = await adminProv.saveCourse(
                  CourseModel(
                    id: existing?.id,
                    courseCode: finalCode,
                    courseName: finalName,
                    semester: selectedSemester,
                    rumpunIlmu: finalRumpun,
                    description: descCtrl.text.trim().isEmpty
                        ? 'Mata kuliah terstruktur pada bidang $finalRumpun.'
                        : descCtrl.text.trim(),
                    youtubeUrl: ytUrl,
                  ),
                  isEdit: existing != null,
                  originalCourseCode: existing?.courseCode,
                );
                if (!ctx.mounted) return;
                if (!ok) {
                  setDlg(() {
                    errorMsg = 'Kode MK "$finalCode" sudah terdaftar.';
                  });
                  return;
                }
                await curriculumProv.loadCurriculumData();
                if (!ctx.mounted) return;
                Navigator.pop(ctx);
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(existing == null
                        ? 'Mata kuliah "$finalName" berhasil ditambahkan ke "$finalRumpun"!'
                        : 'Perubahan mata kuliah "$finalName" disimpan!'),
                  ),
                );
              },
              child: Text(existing == null ? 'Simpan MK' : 'Simpan Perubahan'),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDeleteCourse(CourseModel course) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Mata Kuliah?'),
        content: Text(
          'Mata kuliah "${course.courseName}" (${course.courseCode}) akan dihapus dari daftar kurikulum.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.crimsonFail,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final adminProv = context.read<AdminProvider>();
              final curriculumProv = context.read<CurriculumProvider>();
              await adminProv.removeCourse(course.courseCode);
              await curriculumProv.loadCurriculumData();
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  void _showAddModuleDialog({ModuleModel? existing, String? presetCourseCode}) {
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final analogyCtrl = TextEditingController(text: existing?.analogy ?? '');
    final bodyCtrl = TextEditingController(text: existing?.contentBody ?? '');
    final codeCtrl = TextEditingController(text: existing?.codeSnippet ?? '');
    final ytCtrl = TextEditingController(text: existing?.youtubeUrl ?? '');
    final courses = context.read<CurriculumProvider>().allCourses;
    String selectedCourse = _safeCourseCode(
      courses,
      existing?.courseCode ?? presetCourseCode ?? 'SBT-ALG-101',
    );

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          title: Text(existing == null
              ? 'Tambah Modul Mading Materi'
              : 'Sunting Modul Mading Materi'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (courses.isNotEmpty)
                  DropdownButtonFormField<String>(
                    initialValue: selectedCourse,
                    isExpanded: true,
                    decoration:
                        const InputDecoration(labelText: 'Mata Kuliah'),
                    items: courses
                        .map((c) => DropdownMenuItem(
                              value: c.courseCode,
                              child: Text(c.courseName),
                            ))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setDlg(() => selectedCourse = v);
                    },
                  ),
                const SizedBox(height: 10),
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Judul Mading'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: ytCtrl,
                  keyboardType: TextInputType.url,
                  decoration: const InputDecoration(
                    labelText: 'Link Video YouTube Materi (Opsional)',
                    hintText: 'https://www.youtube.com/watch?v=...',
                    prefixIcon: Icon(Icons.ondemand_video_rounded),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: analogyCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                      labelText: 'Analogi Mudah Dipahami'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: bodyCtrl,
                  maxLines: 3,
                  decoration:
                      const InputDecoration(labelText: 'Penjelasan Materi'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: codeCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                      labelText: 'Potongan Kode Program (Snippet)'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Batal')),
            ElevatedButton(
              onPressed: () async {
                if (titleCtrl.text.trim().isEmpty) return;
                final adminProv = context.read<AdminProvider>();
                final curriculumProv = context.read<CurriculumProvider>();
                await adminProv.saveModule(
                      ModuleModel(
                        id: existing?.id,
                        courseCode: selectedCourse,
                        title: titleCtrl.text.trim(),
                        summary: titleCtrl.text.trim(),
                        analogy: analogyCtrl.text.trim(),
                        contentBody: bodyCtrl.text.trim(),
                        codeSnippet: codeCtrl.text.trim(),
                        youtubeUrl: ytCtrl.text.trim(),
                      ),
                    );
                await curriculumProv.loadCurriculumData();
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Publikasikan Mading'),
            ),
          ],
        ),
      ),
    );
  }

  void _showApiImportSheet() {
    String source = 'opentdb';
    final keyCtrl = TextEditingController();
    final courses = context.read<CurriculumProvider>().allCourses;
    String targetCourse = _safeCourseCode(courses, 'SBT-ALG-201');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Padding(
          padding: EdgeInsets.fromLTRB(
              20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Import & Kurasi Soal dari API Informatika',
                style:
                    AppTheme.jakarta(fontSize: 17, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Text(
                'Soal hasil import masuk sebagai DRAFT untuk disunting & dipadankan ke mata kuliah terkait sebelum dirilis.',
                style: AppTheme.jakarta(
                    fontSize: 12.5, color: AppColors.slateMuted),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: source,
                decoration: const InputDecoration(labelText: 'Sumber API'),
                items: const [
                  DropdownMenuItem(
                      value: 'opentdb',
                      child: Text('OpenTDB — Computer Science (Category 18)')),
                  DropdownMenuItem(
                      value: 'quizapi',
                      child: Text('QuizAPI.io — Programming & Code')),
                ],
                onChanged: (v) {
                  if (v != null) setModal(() => source = v);
                },
              ),
              const SizedBox(height: 12),
              if (courses.isNotEmpty)
                DropdownButtonFormField<String>(
                  initialValue: targetCourse,
                  isExpanded: true,
                  decoration: const InputDecoration(
                      labelText: 'Target Mata Kuliah'),
                  items: courses
                      .map((c) => DropdownMenuItem(
                            value: c.courseCode,
                            child: Text(c.courseName),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setModal(() => targetCourse = v);
                  },
                ),
              if (source == 'quizapi') ...[
                const SizedBox(height: 12),
                TextField(
                  controller: keyCtrl,
                  decoration: const InputDecoration(
                    labelText: 'QuizAPI.io API Key (Kosongkan untuk demo)',
                  ),
                ),
              ],
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  final adminProv = context.read<AdminProvider>();
                  final count = await adminProv.importApiDrafts(
                    source: source,
                    courseCode: targetCourse,
                    apiKey: keyCtrl.text,
                  );
                  if (!ctx.mounted) return;
                  Navigator.pop(ctx);
                  messenger.showSnackBar(
                    SnackBar(
                      content: Text(
                          '$count soal berhasil diimpor sebagai DRAFT. Silakan sunting sebelum rilis!'),
                    ),
                  );
                },
                icon: const Icon(Icons.cloud_download_rounded),
                label: const Text('Tarik Soal ke Draft Kurasi'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final adminProv = context.watch<AdminProvider>();
    final curr = context.watch<CurriculumProvider>();
    final admin = context.watch<AuthProvider>().currentAdmin;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.midnightNavy,
        foregroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Admin Command Dashboard',
              style: AppTheme.jakarta(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: Colors.white),
            ),
            Text(
              admin?.name ?? 'Lead Platform & Content Director',
              style: AppTheme.jakarta(
                  fontSize: 11.5, color: AppColors.champagneGold),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Keluar Portal Admin',
            onPressed: () async {
              await context.read<AuthProvider>().logout();
              if (!context.mounted) return;
              Navigator.pushNamedAndRemoveUntil(
                  context, '/login', (route) => false);
            },
            icon: const Icon(Icons.logout_rounded,
                color: AppColors.champagneGold),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: AppColors.midnightNavy,
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _adminTab(0, 'Analitik'),
                  _adminTab(1, 'Jalur Keahlian'),
                  _adminTab(2, 'Mading & Bank Soal'),
                  _adminTab(3, 'Lab UI/UX'),
                ],
              ),
            ),
          ),
          Expanded(
            child: adminProv.isBusy
                ? const Center(child: CircularProgressIndicator())
                : IndexedStack(
                    index: _tabIndex,
                    children: [
                      _buildAnalyticsView(adminProv, curr),
                      _buildClassesView(adminProv),
                      _buildContentBankView(adminProv),
                      const AdminUiShowcaseTab(),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _adminTab(int idx, String label) {
    final active = _tabIndex == idx;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: () => setState(() => _tabIndex = idx),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: active ? AppColors.champagneGold : Colors.white12,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            label,
            style: AppTheme.jakarta(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: active ? AppColors.midnightNavy : Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAnalyticsView(AdminProvider adminProv, CurriculumProvider curr) {
    final s = adminProv.stats;
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.55,
          children: [
            _kpiCard('Total Peserta', '${s['users']}', Icons.groups_rounded),
            _kpiCard('Kelompok Aktif', '${s['classes']}', Icons.class_rounded),
            _kpiCard('Total Mata Kuliah', '${curr.allCourses.length}',
                Icons.menu_book_rounded),
            _kpiCard('Bank Soal', '${s['questions']}', Icons.quiz_rounded),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          'Distribusi Modul & Bank Soal per Jalur Keahlian',
          style: AppTheme.jakarta(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        ...List.generate(7, (idx) {
          final sem = idx + 1;
          final coursesInSem =
              curr.allCourses.where((c) => c.semester == sem).toList();
          final codesInSem = coursesInSem.map((c) => c.courseCode).toSet();
          final qCount = adminProv.allQuestions
              .where((q) => codesInSem.contains(q.courseCode))
              .length;

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: NeoBrutalCard(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.midnightNavy,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'Sem $sem',
                      style: AppTheme.mono(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.champagneGold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '${coursesInSem.length} Mata Kuliah Terdaftar',
                      style: AppTheme.jakarta(
                          fontSize: 13.5, fontWeight: FontWeight.w700),
                    ),
                  ),
                  Text(
                    '$qCount Soal',
                    style: AppTheme.mono(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: AppColors.emeraldPass,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _kpiCard(String title, String val, IconData icon) {
    return NeoBrutalCard(
      backgroundColor: AppColors.midnightNavy,
      borderColor: AppColors.champagneGold,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.champagneGold, size: 20),
              const Spacer(),
              Text(
                val,
                style: AppTheme.mono(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            title,
            style: AppTheme.jakarta(fontSize: 12, color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _buildClassesView(AdminProvider adminProv) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        ElevatedButton.icon(
          onPressed: _showCreateClassDialog,
          icon: const Icon(Icons.add_circle_outline_rounded),
          label: const Text('Buat Kelas Baru (Auto 6-Digit Kode)'),
        ),
        const SizedBox(height: 14),
        ...adminProv.classes.map((cls) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: NeoBrutalCard(
                onTap: () => _showClassMembersSheet(cls),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.midnightNavy,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        cls.classCode,
                        style: AppTheme.mono(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AppColors.champagneGold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(cls.className,
                              style: AppTheme.jakarta(
                                  fontSize: 14.5, fontWeight: FontWeight.w800)),
                          Text('Kode MK: ${cls.courseCode} • Klik lihat nilai',
                              style: AppTheme.jakarta(
                                  fontSize: 12, color: AppColors.slateMuted)),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Salin Kode Kelas',
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: cls.classCode));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                              content:
                                  Text('Kode kelas ${cls.classCode} disalin!')),
                        );
                      },
                      icon: const Icon(Icons.copy_rounded, size: 18),
                    ),
                  ],
                ),
              ),
            )),
      ],
    );
  }

  Widget _buildContentBankView(AdminProvider adminProv) {
    final curr = context.watch<CurriculumProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final orderedRumpun = curr.rumpunCategories;
    final qLower = _bankSearchQuery.trim().toLowerCase();

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.champagneGold,
            foregroundColor: AppColors.midnightNavy,
            minimumSize: const Size(double.infinity, 48),
          ),
          onPressed: () => _showAddOrEditCourseDialog(),
          icon: const Icon(Icons.create_new_folder_rounded, size: 20),
          label: const Text('+ Tambah Judul Besar & Mata Kuliah'),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => _showAddModuleDialog(),
                icon: const Icon(Icons.post_add_rounded, size: 18),
                label: const Text('+ Mading'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => _showAddQuestionDialog(),
                icon: const Icon(Icons.add_task_rounded, size: 18),
                label: const Text('+ Soal'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: _showApiImportSheet,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(double.infinity, 48),
            side: BorderSide(
              color: isDark ? AppColors.champagneGold : AppColors.midnightNavy,
              width: 1.5,
            ),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          icon: const Icon(Icons.cloud_sync_rounded),
          label: const Text('Import & Kurasi Soal dari API Informatika'),
        ),
        const SizedBox(height: 14),
        TextField(
          onChanged: (v) => setState(() => _bankSearchQuery = v),
          decoration: const InputDecoration(
            hintText: 'Cari kode MK, nama mata kuliah, atau teks soal...',
            prefixIcon: Icon(Icons.search_rounded),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Bank Soal Dikelompokkan per Bidang (${adminProv.allQuestions.length} Soal)',
          style: AppTheme.jakarta(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        ...orderedRumpun.map((rumpun) {
          final coursesInRumpun = curr.allCourses.where((c) {
            if (c.rumpunIlmu != rumpun) return false;
            if (qLower.isEmpty) return true;
            final matchCourse = c.courseCode.toLowerCase().contains(qLower) ||
                c.courseName.toLowerCase().contains(qLower);
            final matchQuestion = adminProv.allQuestions.any((q) =>
                q.courseCode == c.courseCode &&
                q.questionText.toLowerCase().contains(qLower));
            return matchCourse || matchQuestion;
          }).toList();

          final codes = coursesInRumpun.map((c) => c.courseCode).toSet();
          final questionsInRumpun = adminProv.allQuestions
              .where((q) => codes.contains(q.courseCode))
              .toList();

          if (coursesInRumpun.isEmpty) return const SizedBox.shrink();

          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: NeoBrutalCard(
              padding: const EdgeInsets.all(14),
              child: Theme(
                data: Theme.of(context)
                    .copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  childrenPadding: const EdgeInsets.only(top: 8),
                  initiallyExpanded:
                      questionsInRumpun.isNotEmpty || qLower.isNotEmpty,
                  title: Text(
                    rumpun,
                    style: AppTheme.jakarta(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      color: isDark ? Colors.white : AppColors.midnightNavy,
                    ),
                  ),
                  subtitle: Text(
                    '${coursesInRumpun.length} Mata Kuliah • ${questionsInRumpun.length} Soal',
                    style: AppTheme.jakarta(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white70 : AppColors.slateMuted,
                    ),
                  ),
                  children: coursesInRumpun.map((course) {
                    final courseQs = questionsInRumpun
                        .where((q) => q.courseCode == course.courseCode)
                        .toList();
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.cyberMidnight
                            : AppColors.warmIvory,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isDark
                              ? AppColors.cyberBorder
                              : AppColors.midnightNavy,
                          width: 1.1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: AppColors.midnightNavy,
                                  borderRadius: BorderRadius.circular(6),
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
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 7, vertical: 3),
                                decoration: BoxDecoration(
                                  color: AppColors.softGold,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  'Semester ${course.semester}',
                                  style: AppTheme.jakarta(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.midnightNavy,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              Text(
                                '${courseQs.length} Soal',
                                style: AppTheme.mono(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.emeraldPass,
                                ),
                              ),
                              const SizedBox(width: 4),
                              InkWell(
                                onTap: () => _showAddQuestionDialog(
                                  presetCourseCode: course.courseCode,
                                ),
                                borderRadius: BorderRadius.circular(6),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 7, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: AppColors.champagneGold,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    '+ Soal',
                                    style: AppTheme.jakarta(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.midnightNavy,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  course.courseName,
                                  style: AppTheme.jakarta(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              IconButton(
                                constraints: const BoxConstraints(),
                                padding: const EdgeInsets.only(left: 6),
                                tooltip: 'Tambah Mading / Link YT',
                                onPressed: () => _showAddModuleDialog(
                                  presetCourseCode: course.courseCode,
                                ),
                                icon: const Icon(Icons.post_add_rounded,
                                    size: 17, color: AppColors.emeraldPass),
                              ),
                              IconButton(
                                constraints: const BoxConstraints(),
                                padding: const EdgeInsets.only(left: 6),
                                tooltip: 'Sunting Mata Kuliah & Link YT',
                                onPressed: () =>
                                    _showAddOrEditCourseDialog(existing: course),
                                icon: const Icon(Icons.edit_note_rounded,
                                    size: 18),
                              ),
                              IconButton(
                                constraints: const BoxConstraints(),
                                padding: const EdgeInsets.only(left: 6),
                                tooltip: 'Hapus Mata Kuliah',
                                onPressed: () => _confirmDeleteCourse(course),
                                icon: const Icon(Icons.delete_outline_rounded,
                                    size: 17, color: AppColors.crimsonFail),
                              ),
                            ],
                          ),
                          if (course.youtubeUrl.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.ondemand_video_rounded,
                                    size: 13, color: Color(0xFFDC2626)),
                                const SizedBox(width: 5),
                                Expanded(
                                  child: Text(
                                    course.youtubeUrl,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTheme.mono(
                                      fontSize: 11,
                                      color: AppColors.slateMuted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                          if (courseQs.isNotEmpty) ...[
                            const Divider(height: 14),
                            ...courseQs.map((q) {
                              final isDraft = q.isPublished == 0;
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '${isDraft ? "[DRAFT] " : ""}${q.questionText}',
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTheme.jakarta(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                          color: isDraft
                                              ? AppColors.amberTag
                                              : (isDark
                                                  ? Colors.white
                                                  : AppColors.inkDark),
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      constraints: const BoxConstraints(),
                                      padding: const EdgeInsets.only(left: 6),
                                      tooltip: 'Sunting / Publikasikan',
                                      onPressed: () =>
                                          _showAddQuestionDialog(existing: q),
                                      icon: const Icon(Icons.edit_rounded,
                                          size: 16),
                                    ),
                                    IconButton(
                                      constraints: const BoxConstraints(),
                                      padding: const EdgeInsets.only(left: 6),
                                      tooltip: 'Hapus Soal',
                                      onPressed: () =>
                                          _confirmDeleteQuestion(adminProv, q),
                                      icon: const Icon(
                                        Icons.delete_outline_rounded,
                                        size: 16,
                                        color: AppColors.crimsonFail,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ],
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}
