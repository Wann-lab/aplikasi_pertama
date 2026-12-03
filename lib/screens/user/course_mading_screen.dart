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
import 'course_summary_screen.dart';
import 'quiz_play_screen.dart';
import '../quiz/course_quiz_lobby_screen.dart';
import 'quiz_setup_dialog.dart';

class _SessionItem {
  final int meetingNumber;
  final String badgeText;
  final Color badgeColor;
  final bool isMajorExam;
  final int questionCount;
  final ModuleModel module;

  const _SessionItem({
    required this.meetingNumber,
    required this.badgeText,
    required this.badgeColor,
    required this.isMajorExam,
    required this.questionCount,
    required this.module,
  });
}

class CourseMadingScreen extends StatefulWidget {
  final CourseModel course;

  const CourseMadingScreen({super.key, required this.course});

  @override
  State<CourseMadingScreen> createState() => _CourseMadingScreenState();
}

class _CourseMadingScreenState extends State<CourseMadingScreen> {
  @override
  void dispose() {
    TtsService.instance.stop();
    super.dispose();
  }

  String _youtubeSearchUrl(String topicTitle) {
    final query = Uri.encodeComponent(
        '${widget.course.courseName} $topicTitle Computer Science Tutorial');
    return 'https://www.youtube.com/results?search_query=$query';
  }

  Future<void> _launchYoutubeUrl(String url) async {
    final uri = Uri.parse(url);
    try {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok && mounted) {
        await Clipboard.setData(ClipboardData(text: url));
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                'Link video pembelajaran disalin ke clipboard! Tempel di browser.'),
          ),
        );
      }
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: url));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Link video pembelajaran disalin ke clipboard!'),
        ),
      );
    }
  }

  List<_SessionItem> _build16Sessions(List<ModuleModel> seeded) {
    final cName = widget.course.courseName;
    final track = widget.course.rumpunIlmu;
    final baseDesc = widget.course.description;

    final weeklySyllabi = <Map<String, String>>[
      {
        'title': 'Fondasi & Paradigma Inti $cName',
        'summary':
            'Pengantar arsitektur konseptual, terminologi standar industri, dan ruang lingkup $cName dalam ekosistem $track.',
        'analogy':
            'Ibarat merancang cetak biru gedung pencakar langit sebelum meletakkan pondasi baja pertama.',
        'diff': 'Fundamental',
        'mins': '12',
      },
      {
        'title': 'Struktur Data, Komponen & Abstraksi $cName',
        'summary':
            'Membedah struktur komponen utama, model representasi, serta pola abstraksi yang digunakan pada $cName.',
        'analogy':
            'Seperti menata rak logistik berkecepatan tinggi agar setiap komponen dapat diakses dalam hitungan milidetik.',
        'diff': 'Fundamental',
        'mins': '14',
      },
      {
        'title': 'Alur Logika, Algoritma & Mekanisme Eksekusi',
        'summary':
            'Analisis langkah demi langkah bagaimana instruksi diproses, dievaluasi, dan dioptimalkan pada $cName.',
        'analogy':
            'Bagaikan konduktor orkestra yang memastikan setiap instrumen masuk pada ketukan yang presisi.',
        'diff': 'Fundamental',
        'mins': '15',
      },
      {
        'title': 'Implementasi Modul & Desain Modular Bersih',
        'summary':
            'Penerapan prinsip Clean Architecture, pemisahan tanggung jawab (separation of concerns), dan keterbacaan kode.',
        'analogy':
            'Seperti merakit blok mesin modular yang mudah diuji, diganti, dan ditingkatkan tanpa membongkar keseluruhan sistem.',
        'diff': 'Menengah',
        'mins': '16',
      },
      {
        'title': 'Manajemen State, Memori & Aliran Data',
        'summary':
            'Pengelolaan siklus hidup data, efisiensi alokasi memori, serta sinkronisasi proses pada $cName.',
        'analogy':
            'Layaknya sistem kontrol lalu lintas udara yang mengatur jalur penerbangan agar bebas tabrakan.',
        'diff': 'Menengah',
        'mins': '15',
      },
      {
        'title': 'Penanganan Error, Edge Cases & Reliabilitas',
        'summary':
            'Strategi defensive engineering, validasi input ketat, dan pemulihan kegagalan sistem secara elegan.',
        'analogy':
            'Seperti sabuk pengaman dan sistem pengereman otomatis yang menjaga keselamatan di kondisi ekstrem.',
        'diff': 'Menengah',
        'mins': '14',
      },
      {
        'title': 'Integrasi Sistem & Konsolidasi Pra-Evaluasi',
        'summary':
            'Menggabungkan seluruh konsep Pertemuan 1–6 dalam satu alur solusi terpadu sebelum memasuki evaluasi tengah program.',
        'analogy':
            'Gladi bersih menyeluruh sebelum peluncuran sistem ke lingkungan produksi global.',
        'diff': 'Menengah',
        'mins': '18',
      },
      // Pertemuan 8: Mid-Track Competency Assessment (MTCA) - 50 Soal
      {
        'title': 'Mid-Track Competency Assessment (MTCA)',
        'summary':
            'Evaluasi kompetensi tengah program (50 soal terkurasi) untuk mengukur penguasaan fondasi dan implementasi Pertemuan 1–7.',
        'analogy':
            'Gerbang verifikasi standar global untuk memastikan kesiapan melangkah ke tingkat arsitektur lanjutan.',
        'diff': 'Ujian Tengah • 50 Soal',
        'mins': '50',
      },
      {
        'title': 'Analisis Kompleksitas & Optimasi Performa',
        'summary':
            'Teknik profiling, pengurangan latensi, serta peningkatan throughput dan efisiensi komputasi pada $cName.',
        'analogy':
            'Menyetel mesin balap Formula 1 agar menghasilkan tenaga maksimal dengan konsumsi energi minimal.',
        'diff': 'Lanjutan',
        'mins': '16',
      },
      {
        'title': 'Pola Desain Lanjutan (Advanced Design Patterns)',
        'summary':
            'Penerapan design patterns berstandar industri untuk memecahkan tantangan skalabilitas pada $cName.',
        'analogy':
            'Menggunakan solusi arsitektural yang telah teruji di ribuan sistem skala dunia.',
        'diff': 'Lanjutan',
        'mins': '16',
      },
      {
        'title': 'Keamanan, Integritas & Tata Kelola Sistem',
        'summary':
            'Perlindungan celah kerentanan umum, enkripsi data, dan audit keamanan pada implementasi $cName.',
        'analogy':
            'Brankas berlapis dengan otentikasi biometrik untuk melindungi aset digital bernilai tinggi.',
        'diff': 'Lanjutan',
        'mins': '15',
      },
      {
        'title': 'Pengujian Otomatis (Automated Testing & QA)',
        'summary':
            'Perancangan unit test, integration test, dan benchmark kualitas untuk menjamin keandalan tanpa regresi.',
        'analogy':
            'Inspeksi kualitas robotik berpresisi tinggi sebelum produk dikirim ke pasar internasional.',
        'diff': 'Lanjutan',
        'mins': '15',
      },
      {
        'title': 'Skalabilitas, Konkurensi & Komputasi Modern',
        'summary':
            'Penanganan beban kerja tinggi, pemrosesan paralel/asinkron, dan kesiapan cloud-native pada $cName.',
        'analogy':
            'Membuka puluhan jalur tol otomatis secara dinamis saat volume kendaraan meningkat drastis.',
        'diff': 'Mahir',
        'mins': '18',
      },
      {
        'title': 'Studi Kasus Industri & Arsitektur Global',
        'summary':
            'Bedah kasus penerapan nyata $cName pada perusahaan teknologi skala global beserta trade-off teknisnya.',
        'analogy':
            'Belajar langsung dari ruang kendali rekayasa sistem berjuta pengguna aktif.',
        'diff': 'Mahir',
        'mins': '18',
      },
      {
        'title': 'Sintesis Proyek & Review Komprehensif',
        'summary':
            'Rangkuman strategis seluruh spektrum materi Pertemuan 1–14 sebagai persiapan akhir menuju Capstone Mastery Examination.',
        'analogy':
            'Menyatukan seluruh kepingan keahlian menjadi portofolio kompetensi yang utuh dan siap diuji.',
        'diff': 'Mahir',
        'mins': '20',
      },
      // Pertemuan 16: Capstone Mastery Examination (CME) - 50 Soal
      {
        'title': 'Capstone Mastery Examination (CME)',
        'summary':
            'Ujian penguasaan akhir berstandar global (50 soal komprehensif). Kelulusan ujian ini menuntaskan modul $cName menuju sertifikasi.',
        'analogy':
            'Ujian sertifikasi puncak yang memvalidasi kompetensi profesional Anda di tingkat global.',
        'diff': 'Ujian Akhir • 50 Soal',
        'mins': '50',
      },
    ];

    final sessions = <_SessionItem>[];
    for (int i = 0; i < 16; i++) {
      final meetingNo = i + 1;
      final item = weeklySyllabi[i];
      final isMtca = meetingNo == 8;
      final isCme = meetingNo == 16;
      final isExam = isMtca || isCme;

      final seededContent = (i < seeded.length && seeded[i].contentBody.isNotEmpty)
          ? seeded[i].contentBody
          : '$baseDesc\n\nPada Pertemuan $meetingNo (${item['title']}), peserta mendalami konsep kunci, standar praktik terbaik industri, serta penerapan teknis $cName untuk membangun solusi yang tangguh, terukur, dan berdaya saing global.';

      final snippet = (i < seeded.length && seeded[i].codeSnippet.isNotEmpty)
          ? seeded[i].codeSnippet
          : '// Pertemuan $meetingNo: ${item['title']}\nvoid runSession$meetingNo() {\n  final module = "$cName";\n  final standard = "Global Mastery Track";\n  print("Sesi $meetingNo • \$module (\$standard)");\n}';

      final seededTitle = (i < seeded.length && seeded[i].title.trim().isNotEmpty)
          ? seeded[i].title.trim()
          : item['title']!;

      final seededAnalogy = (i < seeded.length && seeded[i].analogy.trim().isNotEmpty)
          ? seeded[i].analogy.trim()
          : item['analogy']!;

      final seededYoutube = (i < seeded.length && seeded[i].youtubeUrl.trim().isNotEmpty)
          ? seeded[i].youtubeUrl.trim()
          : '';

      final mod = ModuleModel(
        courseCode: widget.course.courseCode,
        title: 'Pertemuan $meetingNo • $seededTitle',
        summary: item['summary']!,
        analogy: seededAnalogy,
        contentBody: seededContent,
        codeSnippet: snippet,
        codeLanguage: 'dart',
        difficulty: item['diff']!,
        estimatedMinutes: int.tryParse(item['mins']!) ?? 15,
        youtubeUrl: seededYoutube,
      );

      String badge;
      Color badgeColor;
      if (isMtca) {
        badge = 'PERTEMUAN 8 • MID-TRACK COMPETENCY ASSESSMENT (50 SOAL)';
        badgeColor = const Color(0xFFB45309);
      } else if (isCme) {
        badge = 'PERTEMUAN 16 • CAPSTONE MASTERY EXAMINATION (50 SOAL)';
        badgeColor = const Color(0xFF991B1B);
      } else if (meetingNo <= 7) {
        badge = 'PERTEMUAN $meetingNo • CORE TRACK';
        badgeColor = AppColors.midnightNavy;
      } else {
        badge = 'PERTEMUAN $meetingNo • ADVANCED TRACK';
        badgeColor = const Color(0xFF1E3A8A);
      }

      sessions.add(
        _SessionItem(
          meetingNumber: meetingNo,
          badgeText: badge,
          badgeColor: badgeColor,
          isMajorExam: isExam,
          questionCount: isExam ? 50 : 10,
          module: mod,
        ),
      );
    }

    if (seeded.length > 16) {
      for (int i = 16; i < seeded.length; i++) {
        final extra = seeded[i];
        final meetingNo = i + 1;
        sessions.add(
          _SessionItem(
            meetingNumber: meetingNo,
            badgeText: 'PERTEMUAN $meetingNo • MODUL TAMBAHAN ADMIN',
            badgeColor: AppColors.midnightNavy,
            isMajorExam: false,
            questionCount: 10,
            module: extra,
          ),
        );
      }
    }

    return sessions;
  }

  @override
  Widget build(BuildContext context) {
    final curr = context.watch<CurriculumProvider>();
    final quizProv = context.watch<QuizProvider>();
    final auth = context.watch<AuthProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final seededModules = curr.modulesForCourse(widget.course.courseCode);
    final sessions = _build16Sessions(seededModules);

    final isDone = auth.completedModules.contains(widget.course.courseCode);
    final bestScore = quizProv.bestScoreForCourse(widget.course.courseCode);
    final progress =
        isDone ? 1.0 : (bestScore > 0 ? (bestScore / 100.0) * 0.85 : 0.0);
    final pct = (progress * 100).round();

    final cardBg = isDark ? AppColors.cyberCard : Colors.white;
    final cardBorder =
        isDark ? AppColors.cyberBorder : const Color(0xFFE6E2D6);

    final courseYoutubeUrl = widget.course.youtubeUrl.trim().isNotEmpty
        ? widget.course.youtubeUrl.trim()
        : _youtubeSearchUrl('');

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 36),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Top Navy Header + Floating Course Summary Card
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  height: MediaQuery.of(context).padding.top + 132,
                  padding: EdgeInsets.fromLTRB(
                    16,
                    MediaQuery.of(context).padding.top + 10,
                    16,
                    0,
                  ),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF0F203E),
                        Color(0xFF1E3A6E),
                      ],
                    ),
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(28),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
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
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            '16 PERTEMUAN & EVALUASI',
                            textAlign: TextAlign.center,
                            style: AppTheme.jakarta(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => CourseSummaryScreen(
                                course: widget.course,
                                module: sessions.first.module,
                                youtubeUrl: courseYoutubeUrl,
                              ),
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(22),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.menu_book_rounded,
                            color: AppColors.midnightNavy,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Floating Course Info Card (No Course Codes!)
                Positioned(
                  left: 18,
                  right: 18,
                  bottom: -44,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: cardBorder, width: 1.2),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: AppColors.softGold,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: AppColors.champagneGold,
                              width: 1.3,
                            ),
                          ),
                          child: const Icon(
                            Icons.workspace_premium_rounded,
                            color: AppColors.midnightNavy,
                            size: 30,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      widget.course.courseName,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTheme.jakarta(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w900,
                                        color: isDark
                                            ? Colors.white
                                            : AppColors.midnightNavy,
                                      ),
                                    ),
                                  ),
                                  if (isDone)
                                    const Icon(
                                      Icons.verified_rounded,
                                      color: AppColors.emeraldPass,
                                      size: 20,
                                    ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${widget.course.rumpunIlmu} • 16 Pertemuan Terstruktur',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTheme.jakarta(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.slateMuted,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(6),
                                      child: LinearProgressIndicator(
                                        value: progress,
                                        minHeight: 6,
                                        backgroundColor: isDark
                                            ? Colors.white12
                                            : const Color(0xFFE5E7EB),
                                        valueColor:
                                            const AlwaysStoppedAnimation<Color>(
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
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 60),

            // 2. Quick Exam Launchers: Pertemuan 8 (MTCA 50 Soal) & Pertemuan 16 (CME 50 Soal)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Text(
                'Ujian Kompetensi Standar Global (50 Soal)',
                style: AppTheme.jakarta(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w900,
                  color: isDark ? Colors.white : AppColors.midnightNavy,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                children: [
                  Expanded(
                    child: _practiceFeatureCard(
                      cardBg: cardBg,
                      cardBorder: AppColors.champagneGold,
                      isDark: isDark,
                      iconBg: const Color(0xFFFEF3C7),
                      icon: Icons.fact_check_rounded,
                      iconColor: const Color(0xFFB45309),
                      title: 'Pertemuan 8 • MTCA',
                      subtitle: 'Mid-Track Exam (50 Soal)',
                      onTap: () {
                        final fiftyQs =
                            quizProv.get10RandomizedQuestionsForCourse(
                          course: widget.course,
                          allCourses: curr.allCourses,
                          count: 50,
                          seedOffset: 808,
                        );
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => QuizPlayScreen(
                              quizTitle:
                                  'Mid-Track Competency Assessment (MTCA): ${widget.course.courseName}',
                              courseCode: widget.course.courseCode,
                              questions: fiftyQs,
                              isExamMode: true,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _practiceFeatureCard(
                      cardBg: cardBg,
                      cardBorder: AppColors.champagneGold,
                      isDark: isDark,
                      iconBg: const Color(0xFFFEE2E2),
                      icon: Icons.military_tech_rounded,
                      iconColor: const Color(0xFF991B1B),
                      title: 'Pertemuan 16 • CME',
                      subtitle: 'Capstone Mastery (50 Soal)',
                      onTap: () {
                        final fiftyQs =
                            quizProv.get10RandomizedQuestionsForCourse(
                          course: widget.course,
                          allCourses: curr.allCourses,
                          count: 50,
                          seedOffset: 1616,
                        );
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => QuizPlayScreen(
                              quizTitle:
                                  'Capstone Mastery Examination (CME): ${widget.course.courseName}',
                              courseCode: widget.course.courseCode,
                              questions: fiftyQs,
                              isExamMode: true,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 3. Direct Rangkuman & Video Pembelajaran YouTube Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CourseSummaryScreen(
                              course: widget.course,
                              module: sessions.first.module,
                              youtubeUrl: courseYoutubeUrl,
                            ),
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(18),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: AppColors.midnightNavy,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: AppColors.champagneGold,
                            width: 1.4,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.auto_awesome_mosaic_rounded,
                              color: AppColors.champagneGold,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                'Buka Rangkuman',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTheme.jakarta(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: InkWell(
                      onTap: () => _launchYoutubeUrl(courseYoutubeUrl),
                      borderRadius: BorderRadius.circular(18),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFDC2626),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.play_circle_fill_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                'Video YouTube',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTheme.jakarta(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            // 4. All 16 Sessions Roadmap (Pertemuan 1 - 16)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Silabus 16 Pertemuan Terstruktur',
                    style: AppTheme.jakarta(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      color: isDark ? Colors.white : AppColors.midnightNavy,
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.softGold,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '16 Sesi',
                      style: AppTheme.mono(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.midnightNavy,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            ...List.generate(sessions.length, (idx) {
              final session = sessions[idx];
              final mod = session.module;
              final ytUrl = mod.youtubeUrl.trim().isNotEmpty
                  ? mod.youtubeUrl.trim()
                  : (widget.course.youtubeUrl.trim().isNotEmpty
                      ? widget.course.youtubeUrl.trim()
                      : _youtubeSearchUrl(mod.title));

              return Padding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
                child: Column(
                  children: [
                    // Session Content Card
                    _timelineMaterialCard(
                      cardBg: session.isMajorExam
                          ? (isDark
                              ? const Color(0xFF172642)
                              : const Color(0xFFFFFBEB))
                          : cardBg,
                      cardBorder: session.isMajorExam
                          ? AppColors.champagneGold
                          : cardBorder,
                      isDark: isDark,
                      badgeText: session.badgeText,
                      badgeColor: session.badgeColor,
                      title: mod.title,
                      subtitle: mod.summary,
                      durationLabel: '${mod.estimatedMinutes} mnt',
                      xpLabel: session.isMajorExam ? '+500 XP' : '+125 XP',
                      isMajorExam: session.isMajorExam,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CourseSummaryScreen(
                              course: widget.course,
                              module: mod,
                              youtubeUrl: ytUrl,
                            ),
                          ),
                        );
                      },
                      onYoutubeTap: () => _launchYoutubeUrl(ytUrl),
                    ),
                    const SizedBox(height: 8),

                    // Dedicated Quiz / 50-Question Exam Action Bar for this Session
                    Material(
                      color: session.isMajorExam
                          ? AppColors.midnightNavy
                          : AppColors.softGold,
                      borderRadius: BorderRadius.circular(16),
                      child: InkWell(
                        onTap: () {
                          final userEmail =
                              context.read<AuthProvider>().currentUser?.email ??
                                  'mahasiswa@ranah.id';
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => CourseQuizLobbyScreen(
                                courseCode: widget.course.courseCode,
                                courseName: widget.course.courseName,
                                userEmail: userEmail,
                              ),
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 11),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: session.isMajorExam
                                  ? AppColors.champagneGold
                                  : AppColors.midnightNavy,
                              width: session.isMajorExam ? 1.8 : 1.2,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: session.isMajorExam
                                      ? AppColors.champagneGold
                                      : AppColors.midnightNavy,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  session.isMajorExam
                                      ? Icons.workspace_premium_rounded
                                      : Icons.quiz_rounded,
                                  color: session.isMajorExam
                                      ? AppColors.midnightNavy
                                      : AppColors.champagneGold,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      session.meetingNumber == 8
                                          ? 'Mulai Mid-Track Competency Assessment'
                                          : session.meetingNumber == 16
                                              ? 'Mulai Capstone Mastery Examination'
                                              : 'Latihan Pertemuan ${session.meetingNumber}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTheme.jakarta(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w900,
                                        color: session.isMajorExam
                                            ? Colors.white
                                            : AppColors.midnightNavy,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 6, vertical: 1.5),
                                          decoration: BoxDecoration(
                                            color: session.isMajorExam
                                                ? const Color(0xFFDC2626)
                                                : AppColors.emeraldPass,
                                            borderRadius:
                                                BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            '${session.questionCount} Soal Terkurasi',
                                            style: AppTheme.jakarta(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w800,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          session.isMajorExam
                                              ? 'Ujian Resmi 50 Menit'
                                              : 'XP 50',
                                          style: AppTheme.mono(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w800,
                                            color: session.isMajorExam
                                                ? AppColors.champagneGold
                                                : AppColors.midnightNavy,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.play_arrow_rounded,
                                color: session.isMajorExam
                                    ? AppColors.champagneGold
                                    : AppColors.midnightNavy,
                                size: 24,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _practiceFeatureCard({
    required Color cardBg,
    required Color cardBorder,
    required bool isDark,
    required Color iconBg,
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: cardBg,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: cardBorder, width: 1.3),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.jakarta(
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        color: isDark ? Colors.white : AppColors.midnightNavy,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.jakarta(
                        fontSize: 10.5,
                        color: AppColors.slateMuted,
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
  }

  Widget _timelineMaterialCard({
    required Color cardBg,
    required Color cardBorder,
    required bool isDark,
    required String badgeText,
    required Color badgeColor,
    required String title,
    required String subtitle,
    required String durationLabel,
    required String xpLabel,
    required bool isMajorExam,
    required VoidCallback onTap,
    required VoidCallback onYoutubeTap,
  }) {
    return Material(
      color: cardBg,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
                color: cardBorder, width: isMajorExam ? 1.6 : 1.2),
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
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: badgeColor,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(18),
                    bottomRight: Radius.circular(14),
                  ),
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
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: onYoutubeTap,
                      child: Container(
                        width: 78,
                        height: 60,
                        decoration: BoxDecoration(
                          color: AppColors.midnightNavy,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.champagneGold,
                            width: 1.2,
                          ),
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Icon(
                              isMajorExam
                                  ? Icons.verified_user_rounded
                                  : Icons.play_circle_fill_rounded,
                              color: AppColors.champagneGold,
                              size: 28,
                            ),
                            Positioned(
                              bottom: 4,
                              right: 5,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 5, vertical: 1),
                                decoration: BoxDecoration(
                                  color: Colors.black87,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  durationLabel,
                                  style: AppTheme.mono(
                                    fontSize: 8.5,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.jakarta(
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                              color: isDark
                                  ? Colors.white
                                  : AppColors.midnightNavy,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            subtitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.jakarta(
                              fontSize: 11.5,
                              color: AppColors.slateMuted,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF22C55E),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  xpLabel,
                                  style: AppTheme.mono(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              if (!isMajorExam)
                                GestureDetector(
                                  onTap: onYoutubeTap,
                                  child: Text(
                                    'Video YT ↗',
                                    style: AppTheme.jakarta(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w800,
                                      color: const Color(0xFFDC2626),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.champagneGold,
                      size: 24,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
