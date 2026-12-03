import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/app_constants.dart';
import '../../core/app_theme.dart';
import '../../models/app_models.dart';
import '../../providers/auth_provider.dart';
import '../../providers/curriculum_provider.dart';
import '../../providers/quiz_provider.dart';
import '../../services/certificate_service.dart';
import '../../widgets/neo_brutal_card.dart';
import 'course_mading_screen.dart';
import 'thesis_analytics_screen.dart';

class ActivityTab extends StatefulWidget {
  const ActivityTab({super.key});

  @override
  State<ActivityTab> createState() => _ActivityTabState();
}

class _ActivityTabState extends State<ActivityTab> {
  String _generatingTrack = '';

  Future<void> _downloadTrackCertificate({
    required BuildContext context,
    required String trackTitle,
    required List<CourseModel> trackCourses,
  }) async {
    final auth = context.read<AuthProvider>();
    final quizProv = context.read<QuizProvider>();
    final recipientName = auth.currentUser?.name ?? 'Mahasiswa SobatTI';
    final recipientEmail = auth.currentUser?.email ?? 'mahasiswa@ranah.id';

    final messenger = ScaffoldMessenger.of(context);
    setState(() => _generatingTrack = trackTitle);
    try {
      final certResult = await CertificateService.downloadAndShareCertificate(
        recipientName: recipientName,
        recipientEmail: recipientEmail,
        trackTitle: trackTitle,
        trackCourses: trackCourses,
        averageScore: quizProv.averageScore,
        avatarPath: auth.avatarPath,
      );
      if (!mounted || !context.mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(
              'Sertifikat PDF siap (${certResult.fileName}) • SHA-256: ${certResult.signatureHash}'),
        ),
      );
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Kredensial Sertifikat SHA-256'),
          content: SelectableText(
            'ID Sertifikat: ${certResult.certificateId}\n'
            'Jalur: $trackTitle\n'
            'Skor: ${certResult.effectiveScore}\n'
            'SHA-256 Hash: ${certResult.signatureHash}',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Clipboard.setData(ClipboardData(
                    text:
                        '${certResult.certificateId} | ${certResult.signatureHash}'));
                Navigator.pop(ctx);
              },
              child: const Text('Salin & Tutup'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Gagal membuat file PDF sertifikat. Coba lagi.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _generatingTrack = '');
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final curr = context.watch<CurriculumProvider>();
    final quizProv = context.watch<QuizProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Group all courses by Major Track (Judul Besar, e.g. Pemrograman & Algoritma)
    final tracks = AppConstants.rumpunIlmuList
        .where((r) => r != 'Semua Rumpun')
        .toList();

    int unlockedCertCount = 0;
    for (final track in tracks) {
      final coursesInTrack =
          curr.allCourses.where((c) => c.rumpunIlmu == track).toList();
      if (coursesInTrack.isNotEmpty &&
          coursesInTrack
              .every((c) => auth.completedModules.contains(c.courseCode))) {
        unlockedCertCount++;
      }
    }

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 108),
        children: [
          Text(
            'Sertifikasi & Rapor Kompetensi',
            style: AppTheme.jakarta(
              fontSize: 21,
              fontWeight: FontWeight.w900,
              color: isDark ? Colors.white : AppColors.midnightNavy,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Selesaikan seluruh mata kuliah pada setiap judul besar bidang keahlian untuk mengunduh Sertifikat PDF Resmi.',
            style: AppTheme.jakarta(
              fontSize: 12.5,
              color: AppColors.slateMuted,
            ),
          ),
          const SizedBox(height: 14),

          // Summary Banner
          NeoBrutalCard(
            backgroundColor: AppColors.midnightNavy,
            borderColor: AppColors.champagneGold,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _metric('Modul Selesai', '${auth.completedModules.length}'),
                _metric('Rata-rata Skor', '${quizProv.averageScore}'),
                _metric('Sertifikat PDF', '$unlockedCertCount / ${tracks.length}'),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.midnightNavy,
              foregroundColor: AppColors.champagneGold,
              padding: const EdgeInsets.symmetric(vertical: 13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: AppColors.champagneGold, width: 1.4),
              ),
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ThesisAnalyticsScreen(),
                ),
              );
            },
            icon: const Icon(Icons.radar_rounded),
            label: Text(
              'Analitik Psikometri BKT, FSRS & Verifikasi SHA-256',
              style: AppTheme.jakarta(
                  fontSize: 13, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 18),

          Text(
            'Sertifikasi Jalur Keahlian (Unduh PDF)',
            style: AppTheme.jakarta(fontSize: 16.5, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 10),

          ...tracks.map((trackTitle) {
            final coursesInTrack = curr.allCourses
                .where((c) => c.rumpunIlmu == trackTitle)
                .toList();
            final totalCourses = coursesInTrack.length;
            final completedCount = coursesInTrack
                .where((c) => auth.completedModules.contains(c.courseCode))
                .length;
            final isEligible =
                totalCourses > 0 && completedCount == totalCourses;
            final progress =
                totalCourses == 0 ? 0.0 : completedCount / totalCourses;
            final isGenerating = _generatingTrack == trackTitle;

            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: NeoBrutalCard(
                backgroundColor: isEligible
                    ? AppColors.midnightNavy
                    : (isDark ? AppColors.cyberCard : Colors.white),
                borderColor: isEligible
                    ? AppColors.champagneGold
                    : (isDark
                        ? AppColors.cyberBorder
                        : const Color(0xFFE2DEC9)),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: isEligible
                                ? AppColors.champagneGold
                                : AppColors.softGold,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            isEligible
                                ? Icons.workspace_premium_rounded
                                : Icons.lock_outline_rounded,
                            color: AppColors.midnightNavy,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                trackTitle,
                                style: AppTheme.jakarta(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
                                  color: isEligible
                                      ? Colors.white
                                      : (isDark
                                          ? Colors.white
                                          : AppColors.midnightNavy),
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                isEligible
                                    ? 'Seluruh $totalCourses mata kuliah telah tuntas! Siap unduh PDF.'
                                    : 'Syarat Sertifikat: Selesaikan $completedCount / $totalCourses mata kuliah',
                                style: AppTheme.jakarta(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: isEligible
                                      ? AppColors.champagneGold
                                      : AppColors.slateMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 7,
                        backgroundColor: isEligible
                            ? Colors.white24
                            : (isDark
                                ? Colors.white12
                                : const Color(0xFFE5E7EB)),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          isEligible
                              ? AppColors.champagneGold
                              : AppColors.emeraldPass,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Course Pills inside this Track
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: coursesInTrack.map((c) {
                        final done =
                            auth.completedModules.contains(c.courseCode);
                        return InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => CourseMadingScreen(course: c),
                              ),
                            );
                          },
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: done
                                  ? AppColors.emeraldPass.withValues(alpha: 0.18)
                                  : (isEligible
                                      ? Colors.white12
                                      : const Color(0xFFF3F4F6)),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: done
                                    ? AppColors.emeraldPass
                                    : Colors.black12,
                                width: 1,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  done
                                      ? Icons.check_circle_rounded
                                      : Icons.radio_button_unchecked_rounded,
                                  size: 13,
                                  color: done
                                      ? AppColors.emeraldPass
                                      : AppColors.slateMuted,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  c.courseName,
                                  style: AppTheme.jakarta(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: isEligible
                                        ? Colors.white
                                        : AppColors.inkDark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),

                    if (isEligible)
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.champagneGold,
                          foregroundColor: AppColors.midnightNavy,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: isGenerating
                            ? null
                            : () => _downloadTrackCertificate(
                                  context: context,
                                  trackTitle: trackTitle,
                                  trackCourses: coursesInTrack,
                                ),
                        icon: isGenerating
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.midnightNavy,
                                ),
                              )
                            : const Icon(Icons.picture_as_pdf_rounded, size: 20),
                        label: Text(
                          isGenerating
                              ? 'Menyusun Sertifikat PDF...'
                              : 'Unduh Sertifikat PDF Resmi',
                          style: AppTheme.jakarta(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w900,
                            color: AppColors.midnightNavy,
                          ),
                        ),
                      )
                    else
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(
                            color: isDark
                                ? AppColors.champagneGold
                                : AppColors.midnightNavy,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          final nextCourse = coursesInTrack.firstWhere(
                            (c) => !auth.completedModules.contains(c.courseCode),
                            orElse: () => coursesInTrack.first,
                          );
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  CourseMadingScreen(course: nextCourse),
                            ),
                          );
                        },
                        icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                        label: Text(
                          'Lanjutkan Mata Kuliah Tersisa (${totalCourses - completedCount} lagi)',
                          style: AppTheme.jakarta(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          }),

          const SizedBox(height: 12),
          Text(
            'Riwayat Evaluasi & Ujian',
            style: AppTheme.jakarta(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          if (quizProv.history.isEmpty)
            const NeoBrutalCard(
              child: Text(
                  'Belum ada riwayat evaluasi. Pilih mata kuliah di Beranda untuk mulai mengerjakan 16 pertemuan!'),
            )
          else
            ...quizProv.history.map((h) {
              final isPass = h.score >= 75;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: NeoBrutalCard(
                  child: Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isPass
                              ? AppColors.emeraldPass
                              : AppColors.crimsonFail,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          '${h.score}',
                          style: AppTheme.mono(
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              h.quizTitle,
                              style: AppTheme.jakarta(
                                  fontSize: 14, fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${h.mode} • ${h.correctCount}/${h.totalQuestions} Benar',
                              style: AppTheme.jakarta(
                                  fontSize: 12, color: AppColors.slateMuted),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _metric(String label, String val) {
    return Column(
      children: [
        Text(
          val,
          style: AppTheme.mono(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: AppColors.champagneGold,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: AppTheme.jakarta(fontSize: 11.5, color: Colors.white70),
        ),
      ],
    );
  }
}
