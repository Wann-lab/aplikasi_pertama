import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/app_models.dart';

class ApiQuizService {
  /// Mengimpor soal dari OpenTDB Computer Science (Category 18) sebagai Draft
  static Future<List<QuestionModel>> fetchFromOpenTdb({
    required String targetCourseCode,
    int amount = 5,
  }) async {
    final uri = Uri.parse(
        'https://opentdb.com/api.php?amount=$amount&category=18&type=multiple');
    try {
      final response = await http.get(uri).timeout(const Duration(seconds: 8));
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body) as Map<String, dynamic>;
        final results = (decoded['results'] as List?) ?? [];
        final List<QuestionModel> drafts = [];

        for (final item in results) {
          final qText = _unescapeHtml(item['question'] ?? '');
          final correct = _unescapeHtml(item['correct_answer'] ?? '');
          final incorrects = ((item['incorrect_answers'] as List?) ?? [])
              .map((e) => _unescapeHtml(e.toString()))
              .toList();

          if (incorrects.length >= 3) {
            final allOpts = [correct, incorrects[0], incorrects[1], incorrects[2]];
            allOpts.shuffle();
            final correctIndex = allOpts.indexOf(correct);
            final correctLetter = ['A', 'B', 'C', 'D'][correctIndex];

            drafts.add(QuestionModel(
              courseCode: targetCourseCode,
              questionType: 'Konsep',
              difficulty: 'Menengah',
              questionText: '[Draft OpenTDB] $qText',
              codeBlock: '',
              optionA: allOpts[0],
              optionB: allOpts[1],
              optionC: allOpts[2],
              optionD: allOpts[3],
              correctOption: correctLetter,
              explanation:
                  'Jawaban benar berdasarkan referensi Computer Science: $correct. (Silakan terjemahkan/sunting sebelum rilis).',
              isPublished: 0, // Masuk sebagai Draft
            ));
          }
        }
        if (drafts.isNotEmpty) return drafts;
      }
    } catch (_) {
      // Fallback jika offline
    }

    // Fallback offline terkurasi bila perangkat tidak terhubung internet
    return [
      QuestionModel(
        courseCode: targetCourseCode,
        questionType: 'Konsep',
        difficulty: 'Menengah',
        questionText:
            '[Draft API Informatika] Struktur data manakah yang bekerja berdasarkan prinsip First-In First-Out (FIFO)?',
        optionA: 'Stack',
        optionB: 'Queue',
        optionC: 'Binary Tree',
        optionD: 'Graph',
        correctOption: 'B',
        explanation:
            'Queue memproses elemen yang masuk paling awal terlebih dahulu (FIFO).',
        isPublished: 0,
      ),
      QuestionModel(
        courseCode: targetCourseCode,
        questionType: 'Konsep',
        difficulty: 'Dasar',
        questionText:
            '[Draft API Informatika] Protokol standar yang digunakan untuk mengamankan lalu lintas web dengan enkripsi TLS adalah...',
        optionA: 'HTTP',
        optionB: 'FTP',
        optionC: 'HTTPS',
        optionD: 'Telnet',
        correctOption: 'C',
        explanation:
            'HTTPS menambahkan lapisan enkripsi SSL/TLS di atas protokol HTTP.',
        isPublished: 0,
      ),
    ];
  }

  /// Mengimpor soal dari QuizAPI.io (jika API key disediakan) atau fallback draft terkurasi
  static Future<List<QuestionModel>> fetchFromQuizApi({
    required String targetCourseCode,
    String apiKey = '',
  }) async {
    if (apiKey.trim().isNotEmpty) {
      try {
        final uri = Uri.parse(
            'https://quizapi.io/api/v1/questions?apiKey=${apiKey.trim()}&limit=5&category=Code');
        final res = await http.get(uri).timeout(const Duration(seconds: 8));
        if (res.statusCode == 200) {
          final list = jsonDecode(res.body) as List;
          final List<QuestionModel> drafts = [];
          for (final item in list) {
            final answers = (item['answers'] as Map<String, dynamic>?) ?? {};
            final corrects =
                (item['correct_answers'] as Map<String, dynamic>?) ?? {};
            String correctLetter = 'A';
            if (corrects['answer_b_correct'] == 'true') correctLetter = 'B';
            if (corrects['answer_c_correct'] == 'true') correctLetter = 'C';
            if (corrects['answer_d_correct'] == 'true') correctLetter = 'D';

            drafts.add(QuestionModel(
              courseCode: targetCourseCode,
              questionType: 'Code Tracing',
              difficulty: 'Menengah',
              questionText: '[Draft QuizAPI] ${item['question'] ?? ''}',
              optionA: (answers['answer_a'] ?? 'Opsi A').toString(),
              optionB: (answers['answer_b'] ?? 'Opsi B').toString(),
              optionC: (answers['answer_c'] ?? 'Opsi C').toString(),
              optionD: (answers['answer_d'] ?? 'Opsi D').toString(),
              correctOption: correctLetter,
              explanation: (item['explanation'] ??
                      'Pembahasan otomatis dari QuizAPI.io.')
                  .toString(),
              isPublished: 0,
            ));
          }
          if (drafts.isNotEmpty) return drafts;
        }
      } catch (_) {}
    }

    return [
      QuestionModel(
        courseCode: targetCourseCode,
        questionType: 'Code Tracing',
        difficulty: 'Menengah',
        questionText:
            '[Draft QuizAPI] Perintah SQL manakah yang digunakan untuk mengambil baris unik tanpa duplikasi?',
        optionA: 'SELECT UNIQUE',
        optionB: 'SELECT DISTINCT',
        optionC: 'SELECT SINGLE',
        optionD: 'SELECT ONLY',
        correctOption: 'B',
        explanation:
            'Klausa SELECT DISTINCT menyaring baris duplikat pada hasil kueri SQL.',
        isPublished: 0,
      ),
    ];
  }

  /// AI Quiz Generator dari Catatan Kuliah (dengan Smart Local NLP Fallback agar tetap berjalan offline)
  static List<QuestionModel> generateQuestionsFromNotes({
    required String notes,
    required String courseCode,
  }) {
    final lines = notes
        .split(RegExp(r'[.\n]+'))
        .map((e) => e.trim())
        .where((e) => e.split(' ').length >= 4)
        .toList();

    final List<QuestionModel> generated = [];
    final definitions = <Map<String, String>>[];

    for (final line in lines) {
      final match = RegExp(
        r'^([A-Za-z0-9\s\-/()]{3,45})\s+(adalah|merupakan|berfungsi untuk|yaitu)\s+(.+)$',
        caseSensitive: false,
      ).firstMatch(line);

      if (match != null) {
        definitions.add({
          'term': match.group(1)!.trim(),
          'verb': match.group(2)!.trim(),
          'desc': match.group(3)!.trim(),
        });
      }
    }

    for (int i = 0; i < definitions.length; i++) {
      final item = definitions[i];
      final distractors = definitions
          .where((d) => d['term'] != item['term'])
          .map((d) => d['desc']!)
          .toList();

      while (distractors.length < 3) {
        distractors.addAll([
          'Protokol perangkat keras khusus untuk mencetak dokumen fisik',
          'Metode penghapusan seluruh tabel basis data secara permanen',
          'Proses kompilasi bahasa rakitan tanpa pengecekan tipe data',
        ]);
      }

      final options = [
        item['desc']!,
        distractors[0],
        distractors[1],
        distractors[2],
      ];
      options.shuffle();
      final idx = options.indexOf(item['desc']!);
      final letter = ['A', 'B', 'C', 'D'][idx];

      generated.add(QuestionModel(
        courseCode: courseCode,
        questionType: 'Konsep',
        difficulty: 'Dasar',
        questionText:
            'Berdasarkan catatan kuliah, pernyataan yang paling tepat mengenai ${item['term']} adalah...',
        optionA: options[0],
        optionB: options[1],
        optionC: options[2],
        optionD: options[3],
        correctOption: letter,
        explanation:
            'Sesuai catatan materi: ${item['term']} ${item['verb']} ${item['desc']}.',
        isPublished: 1,
      ));
    }

    if (generated.isEmpty && lines.isNotEmpty) {
      final first = lines.first;
      generated.add(QuestionModel(
        courseCode: courseCode,
        questionType: 'Konsep',
        difficulty: 'Dasar',
        questionText:
            'Inti konsep utama yang dijelaskan pada ringkasan catatan kuliah berikut adalah...',
        codeBlock: first,
        optionA: 'Penerapan prinsip terstruktur sesuai definisi pada catatan di atas',
        optionB: 'Pengabaian validasi masukan pada lapisan antarmuka',
        optionC: 'Penghapusan seluruh indeks pencarian pada sistem',
        optionD: 'Penggunaan memori statis tanpa pembebasan alokasi',
        correctOption: 'A',
        explanation: 'Ringkasan langsung dari catatan kuliah: "$first".',
        isPublished: 1,
      ));
    }

    return generated;
  }

  static String _unescapeHtml(String text) {
    return text
        .replaceAll('&quot;', '"')
        .replaceAll('&#039;', "'")
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>');
  }
}
