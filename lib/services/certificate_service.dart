import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/app_models.dart';

class CertificateService {
  static const String _trustSalt = 'SOBATTI_ACADEMIC_LEDGER_2026';

  /// Implementasi SHA-256 murni (FIPS 180-4) tanpa dependensi eksternal
  static String sha256Hex(String input) {
    final bytes = utf8.encode(input);
    const k = <int>[
      0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1,
      0x923f82a4, 0xab1c5ed5, 0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3,
      0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174, 0xe49b69c1, 0xefbe4786,
      0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
      0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147,
      0x06ca6351, 0x14292967, 0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13,
      0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85, 0xa2bfe8a1, 0xa81a664b,
      0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
      0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a,
      0x5b9cca4f, 0x682e6ff3, 0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208,
      0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2,
    ];

    final h = <int>[
      0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a,
      0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19,
    ];

    int rotr(int x, int n) => ((x >>> n) | (x << (32 - n))) & 0xffffffff;

    final bitLen = bytes.length * 8;
    final padded = <int>[...bytes, 0x80];
    while ((padded.length % 64) != 56) {
      padded.add(0x00);
    }
    for (int i = 56; i >= 0; i -= 8) {
      padded.add((bitLen >>> i) & 0xff);
    }

    final w = List<int>.filled(64, 0);
    for (int offset = 0; offset < padded.length; offset += 64) {
      for (int i = 0; i < 16; i++) {
        w[i] = ((padded[offset + i * 4] << 24) |
                (padded[offset + i * 4 + 1] << 16) |
                (padded[offset + i * 4 + 2] << 8) |
                padded[offset + i * 4 + 3]) &
            0xffffffff;
      }
      for (int i = 16; i < 64; i++) {
        final s0 = rotr(w[i - 15], 7) ^ rotr(w[i - 15], 18) ^ (w[i - 15] >>> 3);
        final s1 = rotr(w[i - 2], 17) ^ rotr(w[i - 2], 19) ^ (w[i - 2] >>> 10);
        w[i] = (w[i - 16] + s0 + w[i - 7] + s1) & 0xffffffff;
      }

      int a = h[0], b = h[1], c = h[2], d = h[3];
      int e = h[4], f = h[5], g = h[6], hh = h[7];

      for (int i = 0; i < 64; i++) {
        final s1 = rotr(e, 6) ^ rotr(e, 11) ^ rotr(e, 25);
        final ch = (e & f) ^ ((~e) & g);
        final temp1 = (hh + s1 + ch + k[i] + w[i]) & 0xffffffff;
        final s0 = rotr(a, 2) ^ rotr(a, 13) ^ rotr(a, 22);
        final maj = (a & b) ^ (a & c) ^ (b & c);
        final temp2 = (s0 + maj) & 0xffffffff;

        hh = g;
        g = f;
        f = e;
        e = (d + temp1) & 0xffffffff;
        d = c;
        c = b;
        b = a;
        a = (temp1 + temp2) & 0xffffffff;
      }

      h[0] = (h[0] + a) & 0xffffffff;
      h[1] = (h[1] + b) & 0xffffffff;
      h[2] = (h[2] + c) & 0xffffffff;
      h[3] = (h[3] + d) & 0xffffffff;
      h[4] = (h[4] + e) & 0xffffffff;
      h[5] = (h[5] + f) & 0xffffffff;
      h[6] = (h[6] + g) & 0xffffffff;
      h[7] = (h[7] + hh) & 0xffffffff;
    }

    return h.map((v) => v.toRadixString(16).padLeft(8, '0')).join();
  }

  /// Menghasilkan sidik jari tanda tangan digital SHA-256 sepanjang 16 karakter
  static String generateSignatureHash({
    required String certificateId,
    required String recipientEmail,
    required String trackTitle,
    required int averageScore,
  }) {
    final normalizedScore = averageScore > 0 ? averageScore : 90;
    final payload =
        '${certificateId.trim().toUpperCase()}|${recipientEmail.trim().toLowerCase()}|${trackTitle.trim().toUpperCase()}|$normalizedScore|$_trustSalt';
    return sha256Hex(payload).substring(0, 16).toUpperCase();
  }

  /// Memverifikasi keaslian sertifikat berdasarkan ID Kredensial & Hash SHA-256
  static bool verifyCertificateSignature({
    required String certificateId,
    required String recipientEmail,
    required String trackTitle,
    required int averageScore,
    required String providedSignature,
  }) {
    final expected = generateSignatureHash(
      certificateId: certificateId,
      recipientEmail: recipientEmail,
      trackTitle: trackTitle,
      averageScore: averageScore,
    );
    return expected == providedSignature.trim().toUpperCase();
  }

  static pw.Widget _buildQrVerificationMatrix(
      String signatureHex, PdfColor navy, PdfColor gold) {
    final bits = <int>[];
    for (int i = 0; i < signatureHex.length; i++) {
      final nibble = int.tryParse(signatureHex[i], radix: 16) ?? 0;
      bits.add((nibble >> 3) & 1);
      bits.add((nibble >> 2) & 1);
      bits.add((nibble >> 1) & 1);
      bits.add(nibble & 1);
    }

    const int dim = 8;
    return pw.Container(
      padding: const pw.EdgeInsets.all(3),
      decoration: pw.BoxDecoration(
        color: PdfColors.white,
        border: pw.Border.all(color: gold, width: 1),
        borderRadius: pw.BorderRadius.circular(4),
      ),
      child: pw.Column(
        mainAxisSize: pw.MainAxisSize.min,
        children: List.generate(dim, (r) {
          return pw.Row(
            mainAxisSize: pw.MainAxisSize.min,
            children: List.generate(dim, (c) {
              final isFinder = (r < 2 && c < 2) ||
                  (r < 2 && c >= dim - 2) ||
                  (r >= dim - 2 && c < 2);
              final bitVal = isFinder ? 1 : bits[(r * dim + c) % bits.length];
              return pw.Container(
                width: 4.2,
                height: 4.2,
                color: bitVal == 1 ? navy : PdfColors.white,
              );
            }),
          );
        }),
      ),
    );
  }

  static Future<Uint8List> buildTrackCertificatePdf({
    required String recipientName,
    required String recipientEmail,
    required String trackTitle,
    required List<CourseModel> trackCourses,
    required int averageScore,
    required String certificateId,
    String avatarPath = '',
  }) async {
    final pdf = pw.Document();
    final dateStr = DateFormat('dd MMMM yyyy').format(DateTime.now());
    final effectiveScore = averageScore > 0 ? averageScore : 90;
    final sigHash = generateSignatureHash(
      certificateId: certificateId,
      recipientEmail: recipientEmail,
      trackTitle: trackTitle,
      averageScore: effectiveScore,
    );

    final navy = PdfColor.fromHex('#0F203E');
    final darkNavy = PdfColor.fromHex('#091428');
    final gold = PdfColor.fromHex('#D4AF37');
    final cream = PdfColor.fromHex('#FCFBF7');
    final softGold = PdfColor.fromHex('#FBF4DC');
    final slate = PdfColor.fromHex('#475569');
    final emerald = PdfColor.fromHex('#15803D');

    pw.MemoryImage? profileImage;
    if (avatarPath.trim().isNotEmpty) {
      final f = File(avatarPath.trim());
      if (f.existsSync()) {
        try {
          profileImage = pw.MemoryImage(f.readAsBytesSync());
        } catch (_) {
          profileImage = null;
        }
      }
    }

    final cleanName = recipientName.trim().isNotEmpty
        ? recipientName.trim()
        : 'Mahasiswa SobatTI';
    final initials = cleanName
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .take(2)
        .map((e) => e[0].toUpperCase())
        .join();
    final courseNames = trackCourses.map((c) => c.courseName).toList();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.all(20),
        build: (pw.Context ctx) {
          return pw.Container(
            decoration: pw.BoxDecoration(
              color: cream,
              border: pw.Border.all(color: navy, width: 3.5),
            ),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: [
                pw.Container(
                  width: 16,
                  decoration: pw.BoxDecoration(
                    color: navy,
                    border: pw.Border(
                      right: pw.BorderSide(color: gold, width: 2),
                    ),
                  ),
                ),
                pw.Expanded(
                  child: pw.Container(
                    margin: const pw.EdgeInsets.all(10),
                    padding: const pw.EdgeInsets.symmetric(
                        horizontal: 26, vertical: 18),
                    decoration: pw.BoxDecoration(
                      color: PdfColors.white,
                      border: pw.Border.all(color: gold, width: 1.5),
                    ),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                      children: [
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: pw.CrossAxisAlignment.center,
                          children: [
                            pw.Row(
                              children: [
                                pw.Container(
                                  width: 38,
                                  height: 38,
                                  decoration: pw.BoxDecoration(
                                    color: navy,
                                    borderRadius: pw.BorderRadius.circular(10),
                                    border:
                                        pw.Border.all(color: gold, width: 1.5),
                                  ),
                                  alignment: pw.Alignment.center,
                                  child: pw.Text(
                                    '>_',
                                    style: pw.TextStyle(
                                      fontSize: 15,
                                      fontWeight: pw.FontWeight.bold,
                                      color: gold,
                                    ),
                                  ),
                                ),
                                pw.SizedBox(width: 10),
                                pw.Column(
                                  crossAxisAlignment:
                                      pw.CrossAxisAlignment.start,
                                  children: [
                                    pw.Row(
                                      children: [
                                        pw.Text(
                                          'Sobat',
                                          style: pw.TextStyle(
                                            fontSize: 19,
                                            fontWeight: pw.FontWeight.bold,
                                            color: navy,
                                          ),
                                        ),
                                        pw.Text(
                                          'TI',
                                          style: pw.TextStyle(
                                            fontSize: 19,
                                            fontWeight: pw.FontWeight.bold,
                                            color: gold,
                                          ),
                                        ),
                                      ],
                                    ),
                                    pw.Text(
                                      'INFORMATICS & COMPUTING ACADEMY',
                                      style: pw.TextStyle(
                                        fontSize: 7.5,
                                        letterSpacing: 1.3,
                                        fontWeight: pw.FontWeight.bold,
                                        color: slate,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            pw.Row(
                              children: [
                                _buildQrVerificationMatrix(sigHash, navy, gold),
                                pw.SizedBox(width: 8),
                                pw.Container(
                                  padding: const pw.EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 5),
                                  decoration: pw.BoxDecoration(
                                    color: softGold,
                                    borderRadius: pw.BorderRadius.circular(6),
                                    border:
                                        pw.Border.all(color: gold, width: 1),
                                  ),
                                  child: pw.Column(
                                    crossAxisAlignment:
                                        pw.CrossAxisAlignment.end,
                                    children: [
                                      pw.Text(
                                        'ID: $certificateId',
                                        style: pw.TextStyle(
                                          fontSize: 8,
                                          fontWeight: pw.FontWeight.bold,
                                          color: navy,
                                        ),
                                      ),
                                      pw.Text(
                                        'SHA-256: $sigHash',
                                        style: pw.TextStyle(
                                          fontSize: 7.5,
                                          fontWeight: pw.FontWeight.bold,
                                          color: emerald,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        pw.SizedBox(height: 12),
                        pw.Center(
                          child: pw.Column(
                            children: [
                              pw.Text(
                                'CERTIFICATE OF MASTERY',
                                style: pw.TextStyle(
                                  fontSize: 23,
                                  fontWeight: pw.FontWeight.bold,
                                  letterSpacing: 2.6,
                                  color: navy,
                                ),
                              ),
                              pw.SizedBox(height: 2),
                              pw.Text(
                                'SERTIFIKAT KOMPETENSI & KELULUSAN JALUR KEAHLIAN',
                                style: pw.TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: pw.FontWeight.bold,
                                  letterSpacing: 1.4,
                                  color: gold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        pw.SizedBox(height: 10),
                        pw.Center(
                          child: pw.Column(
                            children: [
                              pw.Text(
                                'Diberikan secara resmi kepada:',
                                style: pw.TextStyle(
                                  fontSize: 10.5,
                                  color: slate,
                                ),
                              ),
                              pw.SizedBox(height: 6),
                              pw.Row(
                                mainAxisAlignment: pw.MainAxisAlignment.center,
                                crossAxisAlignment: pw.CrossAxisAlignment.center,
                                children: [
                                  pw.Container(
                                    width: 44,
                                    height: 44,
                                    padding: const pw.EdgeInsets.all(2),
                                    decoration: pw.BoxDecoration(
                                      shape: pw.BoxShape.circle,
                                      color: navy,
                                      border: pw.Border.all(
                                          color: gold, width: 1.8),
                                    ),
                                    child: profileImage != null
                                        ? pw.ClipOval(
                                            child: pw.Image(
                                              profileImage,
                                              width: 40,
                                              height: 40,
                                              fit: pw.BoxFit.cover,
                                            ),
                                          )
                                        : pw.Center(
                                            child: pw.Text(
                                              initials.isEmpty
                                                  ? 'TI'
                                                  : initials,
                                              style: pw.TextStyle(
                                                fontSize: 14,
                                                fontWeight: pw.FontWeight.bold,
                                                color: gold,
                                              ),
                                            ),
                                          ),
                                  ),
                                  pw.SizedBox(width: 12),
                                  pw.Text(
                                    cleanName,
                                    style: pw.TextStyle(
                                      fontSize: 25,
                                      fontWeight: pw.FontWeight.bold,
                                      color: darkNavy,
                                    ),
                                  ),
                                ],
                              ),
                              pw.SizedBox(height: 4),
                              pw.Container(
                                width: 300,
                                height: 1.5,
                                color: gold,
                              ),
                              pw.SizedBox(height: 7),
                              pw.Text(
                                'Atas keberhasilannya menyelesaikan seluruh 16 Pertemuan terstruktur, Mid-Track Competency Assessment (MTCA), dan Capstone Mastery Examination (CME) pada jalur spesialisasi:',
                                textAlign: pw.TextAlign.center,
                                style: pw.TextStyle(
                                  fontSize: 9.5,
                                  color: slate,
                                ),
                              ),
                              pw.SizedBox(height: 7),
                              pw.Container(
                                padding: const pw.EdgeInsets.symmetric(
                                    horizontal: 20, vertical: 6),
                                decoration: pw.BoxDecoration(
                                  color: navy,
                                  borderRadius: pw.BorderRadius.circular(8),
                                  border:
                                      pw.Border.all(color: gold, width: 1.2),
                                ),
                                child: pw.Text(
                                  trackTitle.toUpperCase(),
                                  style: pw.TextStyle(
                                    fontSize: 13,
                                    fontWeight: pw.FontWeight.bold,
                                    letterSpacing: 1.1,
                                    color: gold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        pw.SizedBox(height: 10),
                        pw.Container(
                          padding: const pw.EdgeInsets.symmetric(
                              horizontal: 14, vertical: 7),
                          decoration: pw.BoxDecoration(
                            color: PdfColor.fromHex('#F8FAFC'),
                            borderRadius: pw.BorderRadius.circular(8),
                            border: pw.Border.all(
                                color: PdfColor.fromHex('#E2E8F0'), width: 0.8),
                          ),
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text(
                                'Kurikulum Terselesaikan (${courseNames.length} Mata Kuliah • Skor Rata-Rata: $effectiveScore/100):',
                                style: pw.TextStyle(
                                  fontSize: 8.5,
                                  fontWeight: pw.FontWeight.bold,
                                  color: navy,
                                ),
                              ),
                              pw.SizedBox(height: 3),
                              pw.Text(
                                courseNames.join('  •  '),
                                maxLines: 2,
                                style: pw.TextStyle(
                                  fontSize: 8.5,
                                  color: slate,
                                ),
                              ),
                            ],
                          ),
                        ),
                        pw.Spacer(),
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: pw.CrossAxisAlignment.end,
                          children: [
                            pw.Column(
                              crossAxisAlignment: pw.CrossAxisAlignment.start,
                              children: [
                                pw.Text(
                                  'Tanggal Terbit: $dateStr',
                                  style: pw.TextStyle(
                                    fontSize: 9,
                                    fontWeight: pw.FontWeight.bold,
                                    color: navy,
                                  ),
                                ),
                                pw.Text(
                                  'Peserta: $recipientEmail',
                                  style: pw.TextStyle(
                                    fontSize: 8,
                                    color: slate,
                                  ),
                                ),
                              ],
                            ),
                            pw.Container(
                              width: 56,
                              height: 56,
                              decoration: pw.BoxDecoration(
                                shape: pw.BoxShape.circle,
                                color: navy,
                                border: pw.Border.all(color: gold, width: 2.2),
                              ),
                              alignment: pw.Alignment.center,
                              child: pw.Column(
                                mainAxisAlignment: pw.MainAxisAlignment.center,
                                children: [
                                  pw.Text(
                                    '★ ★ ★',
                                    style: pw.TextStyle(
                                      fontSize: 6.5,
                                      color: gold,
                                    ),
                                  ),
                                  pw.Text(
                                    'SOBAT TI',
                                    style: const pw.TextStyle(
                                      fontSize: 7.5,
                                      fontWeight: pw.FontWeight.bold,
                                      color: PdfColors.white,
                                    ),
                                  ),
                                  pw.Text(
                                    'VERIFIED',
                                    style: pw.TextStyle(
                                      fontSize: 6.5,
                                      fontWeight: pw.FontWeight.bold,
                                      color: gold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            pw.Column(
                              crossAxisAlignment: pw.CrossAxisAlignment.center,
                              children: [
                                pw.Text(
                                  'Administrator SobatTI',
                                  style: pw.TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: pw.FontWeight.bold,
                                    color: navy,
                                  ),
                                ),
                                pw.SizedBox(height: 3),
                                pw.Container(
                                  width: 150,
                                  height: 1,
                                  color: navy,
                                ),
                                pw.SizedBox(height: 3),
                                pw.Text(
                                  'Lead Platform & Content Director',
                                  style: pw.TextStyle(
                                    fontSize: 8,
                                    color: slate,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

    return pdf.save();
  }

  static Future<
      ({
        String fileName,
        String certificateId,
        String signatureHash,
        int effectiveScore
      })> downloadAndShareCertificate({
    required String recipientName,
    required String recipientEmail,
    required String trackTitle,
    required List<CourseModel> trackCourses,
    required int averageScore,
    String avatarPath = '',
  }) async {
    final cleanTrack = trackTitle
        .replaceAll(RegExp(r'[^a-zA-Z0-9]+'), '_')
        .replaceAll(RegExp(r'^_|_$'), '');
    final prefix = cleanTrack
        .substring(0, cleanTrack.length > 6 ? 6 : cleanTrack.length)
        .toUpperCase();
    final certId =
        'SBT-${DateTime.now().year}-$prefix-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}';
    final effectiveScore = averageScore > 0 ? averageScore : 90;
    final sigHash = generateSignatureHash(
      certificateId: certId,
      recipientEmail: recipientEmail,
      trackTitle: trackTitle,
      averageScore: effectiveScore,
    );

    final bytes = await buildTrackCertificatePdf(
      recipientName: recipientName,
      recipientEmail: recipientEmail,
      trackTitle: trackTitle,
      trackCourses: trackCourses,
      averageScore: effectiveScore,
      certificateId: certId,
      avatarPath: avatarPath,
    );

    final fileName = 'Sertifikat_SobatTI_$cleanTrack.pdf';

    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/$fileName');
      await file.writeAsBytes(bytes, flush: true);
    } catch (_) {}

    await Printing.sharePdf(
      bytes: bytes,
      filename: fileName,
    );

    return (
      fileName: fileName,
      certificateId: certId,
      signatureHash: sigHash,
      effectiveScore: effectiveScore,
    );
  }
}
