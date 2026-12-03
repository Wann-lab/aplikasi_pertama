import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_constants.dart';
import '../../core/app_theme.dart';
import '../../providers/curriculum_provider.dart';
import '../../providers/quiz_provider.dart';
import '../../services/certificate_service.dart';
import '../../services/thesis_analytics_engine.dart';
import '../../widgets/neo_brutal_card.dart';
import 'course_mading_screen.dart';
import 'quiz_play_screen.dart';

class ThesisAnalyticsScreen extends StatefulWidget {
  const ThesisAnalyticsScreen({super.key});

  @override
  State<ThesisAnalyticsScreen> createState() => _ThesisAnalyticsScreenState();
}

class _ThesisAnalyticsScreenState extends State<ThesisAnalyticsScreen> {
  final _certIdCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _scoreCtrl = TextEditingController(text: '90');
  final _sigCtrl = TextEditingController();
  String _selectedTrack = 'Pemrograman & Algoritma';
  bool? _verifyResult;

  @override
  void dispose() {
    _certIdCtrl.dispose();
    _emailCtrl.dispose();
    _scoreCtrl.dispose();
    _sigCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curr = context.watch<CurriculumProvider>();
    final quizProv = context.watch<QuizProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final courseMastery = quizProv.bktMasteryByCourse;
    final rumpunLabels = AppConstants.rumpunIlmuList
        .where((r) => r != 'Semua Rumpun')
        .toList();

    final rumpunValues = rumpunLabels.map((r) {
      final courses =
          curr.allCourses.where((c) => c.rumpunIlmu == r).toList();
      if (courses.isEmpty) return 0.25;
      final sum = courses.fold<double>(
          0.0, (acc, c) => acc + (courseMastery[c.courseCode] ?? 0.25));
      return (sum / courses.length).clamp(0.05, 0.99);
    }).toList();

    final dueFsrsQuestions = quizProv.getDueFsrsQuestions(limit: 10);
    final dagGaps = ThesisAnalyticsEngine.diagnosePrerequisiteGaps(
      allCourses: curr.allCourses,
      courseMasteryMap: courseMastery,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Analitik Psikometri & FSRS',
          style: AppTheme.jakarta(fontWeight: FontWeight.w900),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 32),
        children: [
          // 1. Radar Chart BKT 7 Rumpun Ilmu
          NeoBrutalCard(
            backgroundColor: AppColors.midnightNavy,
            borderColor: AppColors.champagneGold,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'PETA PENGUASAAN BKT (7 RUMPUN ILMU)',
                  style: AppTheme.mono(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.champagneGold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Probabilitas penguasaan konsep berbasis Bayesian Knowledge Tracing',
                  style: AppTheme.jakarta(fontSize: 12, color: Colors.white70),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 230,
                  child: CustomPaint(
                    size: const Size(double.infinity, 230),
                    painter: _BktRadarPainter(
                      labels: const [
                        'ALG',
                        'MTK',
                        'SYS',
                        'RPL',
                        'DSA',
                        'SEC',
                        'LIT'
                      ],
                      values: rumpunValues,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // 2. FSRS Error Notebook & Remedial Queue
          NeoBrutalCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(Icons.psychology_alt_rounded,
                        color: AppColors.crimsonFail, size: 24),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'FSRS Error Notebook (${quizProv.fsrsCards.length} Kartu)',
                        style: AppTheme.jakarta(
                            fontSize: 15.5, fontWeight: FontWeight.w900),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Soal keliru atau Miskonsepsi dijadwalkan ulang otomatis menggunakan kurva retensi FSRS R(t) = exp(ln(0.9) · t/S).',
                  style: AppTheme.jakarta(
                      fontSize: 12, color: AppColors.slateMuted),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: dueFsrsQuestions.isEmpty
                      ? null
                      : () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => QuizPlayScreen(
                                quizTitle: 'Remedial Terjadwal FSRS',
                                courseCode: 'FSRS-REMEDIAL',
                                questions: dueFsrsQuestions,
                                isExamMode: false,
                              ),
                            ),
                          );
                        },
                  icon: const Icon(Icons.bolt_rounded),
                  label: Text(dueFsrsQuestions.isEmpty
                      ? 'Belum Ada Soal Jatuh Tempo'
                      : 'Latih Ulang ${dueFsrsQuestions.length} Soal Jatuh Tempo (FSRS)'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // 3. DAG Prerequisite Root-Cause Diagnostics
          Text(
            'Pelacakan Prasyarat Kurikulum (DAG)',
            style: AppTheme.jakarta(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: isDark ? Colors.white : AppColors.midnightNavy,
            ),
          ),
          const SizedBox(height: 8),
          if (dagGaps.isEmpty)
            const NeoBrutalCard(
              child: Text(
                'Graf prasyarat (DAG) terpantau seimbang. Kerjakan evaluasi pada modul lanjutan untuk mendeteksi akar kelemahan prasyarat.',
              ),
            )
          else
            ...dagGaps.take(5).map((gap) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: NeoBrutalCard(
                    borderColor: AppColors.champagneGold,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${gap.weakCourse.courseCode} • ${gap.weakCourse.courseName}',
                          style: AppTheme.jakarta(
                              fontSize: 13.5, fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Penguasaan BKT: ${(gap.weakMastery * 100).round()}% — Disarankan memperkuat prasyarat:',
                          style: AppTheme.jakarta(
                              fontSize: 12, color: AppColors.slateMuted),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: gap.weakPrerequisites
                              .map((pre) => ActionChip(
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => CourseMadingScreen(
                                              course: pre),
                                        ),
                                      );
                                    },
                                    label: Text(
                                      '${pre.courseCode} (${pre.courseName})',
                                      style: AppTheme.jakarta(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700),
                                    ),
                                  ))
                              .toList(),
                        ),
                      ],
                    ),
                  ),
                )),
          const SizedBox(height: 18),

          // 4. SHA-256 Certificate Authenticity Verifier
          Text(
            'Verifikator Sertifikat Kriptografi (SHA-256)',
            style: AppTheme.jakarta(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: isDark ? Colors.white : AppColors.midnightNavy,
            ),
          ),
          const SizedBox(height: 8),
          NeoBrutalCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Uji integritas ID Sertifikat & sidik jari digital SHA-256 untuk memastikan dokumen PDF belum dimodifikasi.',
                  style: AppTheme.jakarta(
                      fontSize: 12, color: AppColors.slateMuted),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _certIdCtrl,
                  decoration: const InputDecoration(
                    labelText: 'ID Sertifikat (mis. SBT-2026-PEMROG-12345)',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _emailCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Email Peserta',
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: _selectedTrack,
                  decoration:
                      const InputDecoration(labelText: 'Jalur Keahlian'),
                  items: rumpunLabels
                      .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _selectedTrack = v);
                  },
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: _scoreCtrl,
                        keyboardType: TextInputType.number,
                        decoration:
                            const InputDecoration(labelText: 'Skor Rata-Rata'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 3,
                      child: TextField(
                        controller: _sigCtrl,
                        textCapitalization: TextCapitalization.characters,
                        decoration: const InputDecoration(
                          labelText: 'Kode SHA-256 (16 Karakter)',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () {
                    final valid = CertificateService.verifyCertificateSignature(
                      certificateId: _certIdCtrl.text,
                      recipientEmail: _emailCtrl.text,
                      trackTitle: _selectedTrack,
                      averageScore: int.tryParse(_scoreCtrl.text.trim()) ?? 90,
                      providedSignature: _sigCtrl.text,
                    );
                    setState(() => _verifyResult = valid);
                  },
                  icon: const Icon(Icons.verified_user_rounded),
                  label: const Text('Verifikasi Tanda Tangan Digital'),
                ),
                if (_verifyResult != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: (_verifyResult!
                              ? AppColors.emeraldPass
                              : AppColors.crimsonFail)
                          .withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: _verifyResult!
                            ? AppColors.emeraldPass
                            : AppColors.crimsonFail,
                      ),
                    ),
                    child: Text(
                      _verifyResult!
                          ? 'VALID ✅ — Tanda tangan kriptografi SHA-256 cocok dengan kredensial resmi SobatTI.'
                          : 'TIDAK VALID ❌ — Hash SHA-256 tidak cocok atau data sertifikat telah diubah.',
                      style: AppTheme.jakarta(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: _verifyResult!
                            ? AppColors.emeraldPass
                            : AppColors.crimsonFail,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BktRadarPainter extends CustomPainter {
  final List<String> labels;
  final List<double> values;

  _BktRadarPainter({required this.labels, required this.values});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) * 0.34;
    final n = labels.length;

    final gridPaint = Paint()
      ..color = Colors.white24
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    for (int ring = 1; ring <= 4; ring++) {
      final r = radius * (ring / 4.0);
      final path = Path();
      for (int i = 0; i < n; i++) {
        final angle = -math.pi / 2 + (2 * math.pi * i / n);
        final pt = Offset(
            center.dx + r * math.cos(angle), center.dy + r * math.sin(angle));
        if (i == 0) {
          path.moveTo(pt.dx, pt.dy);
        } else {
          path.lineTo(pt.dx, pt.dy);
        }
      }
      path.close();
      canvas.drawPath(path, gridPaint);
    }

    final dataPath = Path();
    for (int i = 0; i < n; i++) {
      final angle = -math.pi / 2 + (2 * math.pi * i / n);
      final v = (i < values.length ? values[i] : 0.25).clamp(0.05, 1.0);
      final pt = Offset(center.dx + radius * v * math.cos(angle),
          center.dy + radius * v * math.sin(angle));
      if (i == 0) {
        dataPath.moveTo(pt.dx, pt.dy);
      } else {
        dataPath.lineTo(pt.dx, pt.dy);
      }

      final lblPt = Offset(center.dx + (radius + 22) * math.cos(angle),
          center.dy + (radius + 22) * math.sin(angle));
      final tp = TextPainter(
        text: TextSpan(
          text: '${labels[i]} ${(v * 100).round()}%',
          style: const TextStyle(
              color: Color(0xFFD4AF37),
              fontSize: 10,
              fontWeight: FontWeight.bold),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(lblPt.dx - tp.width / 2, lblPt.dy - tp.height / 2));
    }
    dataPath.close();

    canvas.drawPath(
      dataPath,
      Paint()
        ..color = const Color(0xFFD4AF37).withValues(alpha: 0.32)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      dataPath,
      Paint()
        ..color = const Color(0xFFD4AF37)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant _BktRadarPainter oldDelegate) => true;
}
