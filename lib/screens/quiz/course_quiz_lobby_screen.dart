import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/quiz_models.dart';
import '../../providers/quiz_provider.dart';
import '../../services/database_helper.dart';
import 'course_quiz_play_screen.dart';

class CourseQuizLobbyScreen extends StatefulWidget {
  final String courseCode;
  final String courseName;
  final String userEmail;

  const CourseQuizLobbyScreen({
    super.key,
    required this.courseCode,
    required this.courseName,
    required this.userEmail,
  });

  @override
  State<CourseQuizLobbyScreen> createState() => _CourseQuizLobbyScreenState();
}

class _CourseQuizLobbyScreenState extends State<CourseQuizLobbyScreen> {
  bool _isLoading = true;
  bool _isStarting = false;
  String? _loadError;
  late CourseQuizRule _rule;
  String _selectedMode = 'practice';
  int _totalQuestions = 0;
  int _masteredQuestions = 0;
  int _todayAttempts = 0;

  @override
  void initState() {
    super.initState();
    _loadCourseRuleAndStats();
  }

  Future<void> _loadCourseRuleAndStats() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    try {
      await context.read<QuizProvider>().ensureQuestionsLoaded();

      final db = DatabaseHelper.instance;
      final rule = await db.getCourseQuizRule(widget.courseCode);
      final stats = await db.getCourseMasteryStats(
        userEmail: widget.userEmail,
        courseCode: widget.courseCode,
      );
      final attempts = await db.getTodayAttemptCount(
        userEmail: widget.userEmail,
        courseCode: widget.courseCode,
      );

      if (!mounted) return;
      setState(() {
        _rule = rule;
        _selectedMode = rule.defaultMode;
        _totalQuestions = stats['total'] ?? 0;
        _masteredQuestions = stats['mastered'] ?? 0;
        _todayAttempts = attempts;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadError = 'Gagal memuat data kuis: $e';
        _isLoading = false;
      });
    }
  }

  bool get _isQuotaExhausted =>
      _rule.maxAttemptsPerDay > 0 && _todayAttempts >= _rule.maxAttemptsPerDay;

  bool get _canStartQuiz =>
      !_isStarting && _totalQuestions > 0 && !_isQuotaExhausted;

  Future<void> _handleResetHistory() async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset Riwayat Soal?'),
        content: const Text(
          'Semua status soal yang sudah dikuasai pada mata kuliah ini akan diatur ulang sehingga dapat diujikan kembali dari awal.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    await DatabaseHelper.instance.resetCourseQuestionHistory(
      userEmail: widget.userEmail,
      courseCode: widget.courseCode,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Riwayat soal mata kuliah berhasil direset.'),
      ),
    );
    await _loadCourseRuleAndStats();
  }

  Future<void> _startQuiz() async {
    if (!_canStartQuiz) return;
    setState(() => _isStarting = true);

    try {
      final session = await DatabaseHelper.instance.startCourseQuizSession(
        courseCode: widget.courseCode,
        userEmail: widget.userEmail,
        overrideMode: _selectedMode,
      );

      if (!mounted) return;

      if (session.questions.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Belum ada soal terbit untuk mata kuliah ini.'),
          ),
        );
        return;
      }

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => CourseQuizPlayScreen(
            courseName: widget.courseName,
            userEmail: widget.userEmail,
            session: session,
          ),
        ),
      );

      if (!mounted) return;
      await _loadCourseRuleAndStats();
    } on StateError catch (err) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err.message)),
      );
    } finally {
      if (mounted) {
        setState(() => _isStarting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Aturan Kuis Mata Kuliah'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _loadError != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _loadError!,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: _loadCourseRuleAndStats,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    // Header Mata Kuliah
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F203E),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              widget.courseCode,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            widget.courseName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: LinearProgressIndicator(
                                  value: _totalQuestions > 0
                                      ? _masteredQuestions / _totalQuestions
                                      : 0,
                                  minHeight: 8,
                                  borderRadius: BorderRadius.circular(6),
                                  backgroundColor: Colors.white24,
                                  color: const Color(0xFF22C55E),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                '$_masteredQuestions / $_totalQuestions dikuasai',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          if (_masteredQuestions > 0) ...[
                            const SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton.icon(
                                onPressed: _handleResetHistory,
                                icon: const Icon(
                                  Icons.refresh,
                                  size: 16,
                                  color: Colors.amberAccent,
                                ),
                                label: const Text(
                                  'Ulangi dari awal',
                                  style: TextStyle(
                                    color: Colors.amberAccent,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Kartu Aturan Resmi Mata Kuliah
                    Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(color: Colors.grey.shade300),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Ketentuan Evaluasi Mata Kuliah',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            _RuleRow(
                              icon: Icons.quiz_outlined,
                              label: 'Target Soal Per Sesi',
                              value: '${_rule.questionCount} soal',
                            ),
                            _RuleRow(
                              icon: Icons.layers_outlined,
                              label: 'Proporsi Tingkat Kesulitan',
                              value:
                                  '${_rule.quotaDasar} Dasar • ${_rule.quotaMenengah} Menengah • ${_rule.quotaHots} HOTS',
                            ),
                            _RuleRow(
                              icon: Icons.scale_outlined,
                              label: 'Bobot Penilaian (Skala 100)',
                              value:
                                  'Dasar ${_rule.weightDasar}p • Menengah ${_rule.weightMenengah}p • HOTS ${_rule.weightHots}p',
                            ),
                            _RuleRow(
                              icon: Icons.timer_outlined,
                              label: 'Batas Waktu Pengerjaan',
                              value:
                                  '${(_rule.durationSeconds / 60).ceil()} menit',
                            ),
                            _RuleRow(
                              icon: Icons.verified_outlined,
                              label: 'Nilai Minimal Lulus (KKM)',
                              value: '${_rule.passingScore}',
                            ),
                            _RuleRow(
                              icon: Icons.shuffle_outlined,
                              label: 'Sistem Anti-Ulang & Acak Opsi',
                              value:
                                  '${_rule.avoidRepeat ? "Anti-Soal Sama Aktif" : "Acak Biasa"} • ${_rule.shuffleOptions ? "Opsi A–D Diacak" : "Urutan Tetap"}',
                            ),
                            if (!_rule.allowModeSwitch)
                              _RuleRow(
                                icon: Icons.lock_outline,
                                label: 'Mode Pengerjaan Terkunci',
                                value: _rule.defaultMode == 'exam'
                                    ? 'Mode Ujian (Exam)'
                                    : 'Mode Latihan (Practice)',
                              ),
                            if (_rule.maxAttemptsPerDay > 0)
                              _RuleRow(
                                icon: Icons.event_repeat_outlined,
                                label: 'Kuota Percobaan Hari Ini',
                                value:
                                    '$_todayAttempts / ${_rule.maxAttemptsPerDay} kali',
                              ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Pilihan Mode Latihan vs Mode Ujian
                    if (_rule.allowModeSwitch) ...[
                      Text(
                        'Pilih Mode Pengerjaan',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _ModeSelectorCard(
                        title: 'Mode Latihan (Practice)',
                        subtitle:
                            'Pembahasan langsung tampil setiap selesai menjawab 1 soal.',
                        icon: Icons.lightbulb_outline,
                        isSelected: _selectedMode == 'practice',
                        onTap: () => setState(() => _selectedMode = 'practice'),
                      ),
                      const SizedBox(height: 8),
                      _ModeSelectorCard(
                        title: 'Mode Ujian / Tryout (Exam)',
                        subtitle:
                            'Simulasi ujian penuh; pembahasan baru dibuka setelah selesai.',
                        icon: Icons.assignment_turned_in_outlined,
                        isSelected: _selectedMode == 'exam',
                        onTap: () => setState(() => _selectedMode = 'exam'),
                      ),
                    ],

                    const SizedBox(height: 24),

                    SizedBox(
                      height: 54,
                      child: ElevatedButton.icon(
                        onPressed: _canStartQuiz ? _startQuiz : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0F203E),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: _isStarting
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.play_arrow_rounded),
                        label: Text(
                          _isStarting
                              ? 'Menyiapkan Paket Soal...'
                              : _totalQuestions == 0
                                  ? 'Soal Belum Tersedia'
                                  : _isQuotaExhausted
                                      ? 'Kuota Harian Habis'
                                      : 'Mulai Kuis Sekarang',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }
}

class _RuleRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _RuleRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 19, color: const Color(0xFF0F203E)),
          const SizedBox(width: 10),
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
            ),
          ),
          Expanded(
            flex: 5,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeSelectorCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _ModeSelectorCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF0F203E).withValues(alpha: 0.06)
              : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? const Color(0xFF0F203E) : Colors.grey.shade300,
            width: isSelected ? 1.8 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? const Color(0xFF0F203E) : Colors.grey,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                  ),
                ],
              ),
            ),
            Icon(
              isSelected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: isSelected ? const Color(0xFF0F203E) : Colors.grey,
            ),
          ],
        ),
      ),
    );
  }
}
