class SeedData {
  static List<Map<String, Object?>> getSemesters() => [
        {'semester_number': 0, 'label': 'Literasi Umum & Keluarga'},
        {'semester_number': 1, 'label': 'Semester 1 — Fondasi Komputasi'},
        {'semester_number': 2, 'label': 'Semester 2 — Struktur & Web'},
        {'semester_number': 3, 'label': 'Semester 3 — PBO, Sistem & AI'},
        {'semester_number': 4, 'label': 'Semester 4 — Rekayasa & Data'},
        {'semester_number': 5, 'label': 'Semester 5 — Platform, Cloud & Kripto'},
        {'semester_number': 6, 'label': 'Semester 6 — ML, IoT & Riset'},
      ];

  static List<Map<String, Object?>> getCourses() => [
        // Modul Pengantar Publik / Pemula
        {
          'course_code': 'SBT-LIT-101',
          'course_name': 'Literasi Komputasi & Keamanan Digital Keluarga',
          'semester': 1,
          'rumpun_ilmu': 'Literasi & Umum',
          'description':
              'Pengenalan cara kerja komputer, berpikir komputasional, keamanan kata sandi, dan anti-penipuan digital untuk pelajar dan orang tua.'
        },
        // SEMESTER 1 (6 Mata Kuliah)
        {
          'course_code': 'SBT-ALG-101',
          'course_name': 'Algoritma Pemrograman',
          'semester': 1,
          'rumpun_ilmu': 'Pemrograman & Algoritma',
          'description':
              'Logika penyusunan langkah penyelesaian masalah sistematis menggunakan flowchart, pseudocode, percabangan, dan perulangan.'
        },
        {
          'course_code': 'SBT-ALG-102',
          'course_name': 'Fundamental Programming',
          'semester': 1,
          'rumpun_ilmu': 'Pemrograman & Algoritma',
          'description':
              'Implementasi dasar pemrograman terstruktur: tipe data, variabel, fungsi, array, dan manajemen memori dasar.'
        },
        {
          'course_code': 'SBT-MTK-101',
          'course_name': 'Kalkulus',
          'semester': 1,
          'rumpun_ilmu': 'Matematika & Komputasi',
          'description':
              'Limit, turunan, integral, dan optimasi fungsi sebagai dasar pemodelan komputasi ilmiah dan machine learning.'
        },
        {
          'course_code': 'SBT-MTK-102',
          'course_name': 'Statistik',
          'semester': 1,
          'rumpun_ilmu': 'Matematika & Komputasi',
          'description':
              'Statistika deskriptif, distribusi probabilitas, pengujian hipotesis, dan analisis korelasi data.'
        },
        {
          'course_code': 'SBT-MTK-103',
          'course_name': 'Aljabar Linear',
          'semester': 1,
          'rumpun_ilmu': 'Matematika & Komputasi',
          'description':
              'Operasi vektor, matriks, determinan, nilai eigen, dan transformasi linear untuk grafika dan kecerdasan buatan.'
        },
        {
          'course_code': 'SBT-SYS-101',
          'course_name': 'Sistem Digital',
          'semester': 1,
          'rumpun_ilmu': 'Sistem & Jaringan',
          'description':
              'Sistem bilangan biner, aljabar Boolean, gerbang logika, rangkaian kombinasional, dan sekuensial.'
        },
        // SEMESTER 2 (6 Mata Kuliah)
        {
          'course_code': 'SBT-ALG-201',
          'course_name': 'Struktur Data',
          'semester': 2,
          'rumpun_ilmu': 'Pemrograman & Algoritma',
          'description':
              'Pengorganisasian data efisien menggunakan Linked List, Stack, Queue, Tree, Hash Table, dan Graph.'
        },
        {
          'course_code': 'SBT-SYS-201',
          'course_name': 'Organisasi dan Arsitektur Komputer',
          'semester': 2,
          'rumpun_ilmu': 'Sistem & Jaringan',
          'description':
              'Arsitektur CPU, set instruksi, pipelining, hierarki cache memori, dan mekanisme I/O perangkat keras.'
        },
        {
          'course_code': 'SBT-RPL-201',
          'course_name': 'Sistem Basis Data',
          'semester': 2,
          'rumpun_ilmu': 'Rekayasa Perangkat Lunak',
          'description':
              'Perancangan ERD, normalisasi relasional, kueri SQL (DDL/DML), indexing, dan transaksi ACID.'
        },
        {
          'course_code': 'SBT-MTK-201',
          'course_name': 'Logika Matematika',
          'semester': 2,
          'rumpun_ilmu': 'Matematika & Komputasi',
          'description':
              'Logika proposisional, predikat, tabel kebenaran, ekuivalensi logis, dan pembuktian formal.'
        },
        {
          'course_code': 'SBT-RPL-202',
          'course_name': 'Pemrograman Web',
          'semester': 2,
          'rumpun_ilmu': 'Rekayasa Perangkat Lunak',
          'description':
              'Pengembangan aplikasi web modern dengan HTML5, CSS3, JavaScript DOM, REST API, dan backend dinamis.'
        },
        {
          'course_code': 'SBT-MTK-202',
          'course_name': 'Matematika Diskrit',
          'semester': 2,
          'rumpun_ilmu': 'Matematika & Komputasi',
          'description':
              'Teori himpunan, relasi, fungsi, kombinatorika, teori graf, dan pohon rentang.'
        },
        // SEMESTER 3 (5 Mata Kuliah)
        {
          'course_code': 'SBT-ALG-301',
          'course_name': 'Pemrograman Berorientasi Objek',
          'semester': 3,
          'rumpun_ilmu': 'Pemrograman & Algoritma',
          'description':
              'Paradigma OOP meliputi Class, Object, Encapsulation, Inheritance, Polymorphism, dan prinsip SOLID.'
        },
        {
          'course_code': 'SBT-SYS-301',
          'course_name': 'Jaringan Komputer',
          'semester': 3,
          'rumpun_ilmu': 'Sistem & Jaringan',
          'description':
              'Model OSI & TCP/IP, subnetting IPv4/IPv6, routing dinamis, DNS, HTTP, dan analisis paket jaringan.'
        },
        {
          'course_code': 'SBT-SYS-302',
          'course_name': 'Sistem Operasi',
          'semester': 3,
          'rumpun_ilmu': 'Sistem & Jaringan',
          'description':
              'Manajemen proses & thread, penjadwalan CPU, sinkronisasi deadlock, memori virtual, dan sistem berkas.'
        },
        {
          'course_code': 'SBT-ALG-302',
          'course_name': 'Kompleksitas Algoritma',
          'semester': 3,
          'rumpun_ilmu': 'Pemrograman & Algoritma',
          'description':
              'Analisis asimtotik Big-O, Omega, Theta, relasi rekurensi, dan kelas masalah P vs NP.'
        },
        {
          'course_code': 'SBT-DSA-301',
          'course_name': 'Artificial Intelligence',
          'semester': 3,
          'rumpun_ilmu': 'Data Science & AI',
          'description':
              'Agen cerdas, algoritma pencarian heuristik (A*, BFS, DFS), representasi pengetahuan, dan logika fuzzy.'
        },
        // SEMESTER 4 (7 Mata Kuliah)
        {
          'course_code': 'SBT-RPL-401',
          'course_name': 'Rekayasa Perangkat Lunak',
          'semester': 4,
          'rumpun_ilmu': 'Rekayasa Perangkat Lunak',
          'description':
              'Siklus hidup SDLC, metodologi Agile/Scrum, spesifikasi kebutuhan SRS, pemodelan UML, dan pengujian perangkat lunak.'
        },
        {
          'course_code': 'SBT-DSA-401',
          'course_name': 'Pengolahan Citra Digital',
          'semester': 4,
          'rumpun_ilmu': 'Data Science & AI',
          'description':
              'Representasi piksel, filtering spasial, deteksi tepi, segmentasi citra, dan ekstraksi fitur visual.'
        },
        {
          'course_code': 'SBT-RPL-402',
          'course_name': 'Interaksi Manusia dan Komputer',
          'semester': 4,
          'rumpun_ilmu': 'Rekayasa Perangkat Lunak',
          'description':
              'Prinsip ergonomi kognitif, evaluasi heuristik Nielsen, desain aksesibilitas universal, dan prototyping.'
        },
        {
          'course_code': 'SBT-ALG-401',
          'course_name': 'Perancangan dan Analisis Algoritma',
          'semester': 4,
          'rumpun_ilmu': 'Pemrograman & Algoritma',
          'description':
              'Strategi Divide and Conquer, Greedy, Dynamic Programming, Backtracking, dan Branch and Bound.'
        },
        {
          'course_code': 'SBT-DSA-402',
          'course_name': 'Data Science',
          'semester': 4,
          'rumpun_ilmu': 'Data Science & AI',
          'description':
              'Pipeline pengolahan data, data wrangling, eksplorasi visual, rekayasa fitur, dan storytelling berbasis data.'
        },
        {
          'course_code': 'SBT-SYS-401',
          'course_name': 'Komputasi Paralel dan Terdistribusi',
          'semester': 4,
          'rumpun_ilmu': 'Sistem & Jaringan',
          'description':
              'Pemrograman multi-core, konsensus terdistribusi, MapReduce, dan toleransi kesalahan sistem terdistribusi.'
        },
        {
          'course_code': 'SBT-SYS-402',
          'course_name': 'Administrasi Sistem Jaringan',
          'semester': 4,
          'rumpun_ilmu': 'Sistem & Jaringan',
          'description':
              'Konfigurasi server Linux, manajemen layanan web/DNS, otomasi shell scripting, dan hardening server.'
        },
        // SEMESTER 5 (8 Mata Kuliah)
        {
          'course_code': 'SBT-LIT-501',
          'course_name': 'Etika Profesi',
          'semester': 5,
          'rumpun_ilmu': 'Literasi & Umum',
          'description':
              'Kode etik insinyur perangkat lunak, hak kekayaan intelektual (HAKI), privasi data, dan regulasi UU ITE.'
        },
        {
          'course_code': 'SBT-RPL-501',
          'course_name': 'Manajemen Proyek Teknologi Informasi',
          'semester': 5,
          'rumpun_ilmu': 'Rekayasa Perangkat Lunak',
          'description':
              'Perencanaan ruang lingkup, estimasi biaya & jadwal, manajemen risiko proyek TI, dan pengendalian mutu.'
        },
        {
          'course_code': 'SBT-RPL-502',
          'course_name': 'Analisis dan Desain Perangkat Lunak',
          'semester': 5,
          'rumpun_ilmu': 'Rekayasa Perangkat Lunak',
          'description':
              'Perancangan arsitektur sistem, Design Patterns (GoF), DFD, ERD detail, dan dokumentasi spesifikasi teknis.'
        },
        {
          'course_code': 'SBT-RPL-503',
          'course_name': 'Pemrograman Berbasis Platform',
          'semester': 5,
          'rumpun_ilmu': 'Rekayasa Perangkat Lunak',
          'description':
              'Pengembangan aplikasi mobile lintas platform menggunakan Flutter, state management, dan penyimpanan lokal.'
        },
        {
          'course_code': 'SBT-DSA-501',
          'course_name': 'Data Mining',
          'semester': 5,
          'rumpun_ilmu': 'Data Science & AI',
          'description':
              'Klasifikasi, klastering (K-Means), aturan asosiasi (Apriori), dan deteksi anomali pada dataset besar.'
        },
        {
          'course_code': 'SBT-SEC-501',
          'course_name': 'Kriptografi',
          'semester': 5,
          'rumpun_ilmu': 'Keamanan Siber',
          'description':
              'Enkripsi simetris (AES), asimetris (RSA/ECC), fungsi hash kriptografis (SHA-256), dan tanda tangan digital.'
        },
        {
          'course_code': 'SBT-MTK-501',
          'course_name': 'Teori Bahasa dan Automata',
          'semester': 5,
          'rumpun_ilmu': 'Matematika & Komputasi',
          'description':
              'Finite Automata (DFA/NFA), ekspresi reguler, tata bahasa bebas konteks (CFG), dan Mesin Turing.'
        },
        {
          'course_code': 'SBT-SYS-501',
          'course_name': 'Cloud Computing',
          'semester': 5,
          'rumpun_ilmu': 'Sistem & Jaringan',
          'description':
              'Model layanan IaaS/PaaS/SaaS, kontainerisasi Docker, orkestrasi layanan awan, dan skalabilitas otomatis.'
        },
        // SEMESTER 6 (6 Mata Kuliah)
        {
          'course_code': 'SBT-SEC-601',
          'course_name': 'Keamanan Data dan Informasi',
          'semester': 6,
          'rumpun_ilmu': 'Keamanan Siber',
          'description':
              'Mitigasi OWASP Top 10 (SQL Injection, XSS, CSRF), keamanan jaringan, manajemen insiden, dan audit keamanan.'
        },
        {
          'course_code': 'SBT-DSA-601',
          'course_name': 'Machine Learning',
          'semester': 6,
          'rumpun_ilmu': 'Data Science & AI',
          'description':
              'Supervised & Unsupervised Learning, regresi, Random Forest, Neural Networks, dan evaluasi metrik model.'
        },
        {
          'course_code': 'SBT-RPL-601',
          'course_name': 'UI / UX Designer',
          'semester': 6,
          'rumpun_ilmu': 'Rekayasa Perangkat Lunak',
          'description':
              'Design Thinking, riset pengguna, wireframing, sistem desain komponen, dan pengujian kegunaan (usability testing).'
        },
        {
          'course_code': 'SBT-SYS-601',
          'course_name': 'Internet of Things',
          'semester': 6,
          'rumpun_ilmu': 'Sistem & Jaringan',
          'description':
              'Arsitektur mikrokontroler (ESP32), protokol komunikasi ringan MQTT/HTTP, sensor aktuator, dan edge analytics.'
        },
        {
          'course_code': 'SBT-LIT-601',
          'course_name': 'Metodologi Penelitian',
          'semester': 6,
          'rumpun_ilmu': 'Literasi & Umum',
          'description':
              'Perumusan masalah riset komputasi, tinjauan pustaka sistematis, desain eksperimen, dan validasi hasil.'
        },
        {
          'course_code': 'SBT-RPL-602',
          'course_name': 'Capstone Project',
          'semester': 6,
          'rumpun_ilmu': 'Rekayasa Perangkat Lunak',
          'description':
              'Proyek rekayasa solusi perangkat lunak terintegrasi berbasis tim untuk menyelesaikan masalah nyata mitra.'
        },
      ];

  static List<Map<String, Object?>> getLearningPackages() => [
        {
          'package_code': 'PKG-FUND-12',
          'title': 'Paket Fundamental Semester 1–2',
          'subtitle': 'Kuasai Algoritma, Struktur Data, Basis Data & Web Dasar',
          'tier': 'Gratis',
          'price_label': 'Gratis',
          'course_codes_csv':
              'SBT-LIT-101,SBT-ALG-101,SBT-ALG-102,SBT-ALG-201,SBT-RPL-201,SBT-RPL-202',
          'badge_color_hex': '15803D',
        },
        {
          'package_code': 'PKG-SE-PRO',
          'title': 'Paket Software Engineering & Mobile',
          'subtitle': 'PBO, RPL, ADPL, Flutter Platform & UI/UX Profesional',
          'tier': 'Pro',
          'price_label': 'Voucher Pro',
          'course_codes_csv':
              'SBT-ALG-301,SBT-RPL-401,SBT-RPL-502,SBT-RPL-503,SBT-RPL-601',
          'badge_color_hex': '0F203E',
        },
        {
          'package_code': 'PKG-AI-PRO',
          'title': 'Paket Data Science & AI',
          'subtitle': 'Statistik, AI, Data Science, Data Mining & Machine Learning',
          'tier': 'Pro',
          'price_label': 'Voucher Pro',
          'course_codes_csv':
              'SBT-MTK-102,SBT-DSA-301,SBT-DSA-402,SBT-DSA-501,SBT-DSA-601',
          'badge_color_hex': '6D28D9',
        },
        {
          'package_code': 'PKG-CYBER-PRO',
          'title': 'Paket Cyber Security & Jaringan',
          'subtitle': 'Jaringan Komputer, Sistem Operasi, Kriptografi & Keamanan Data',
          'tier': 'Pro',
          'price_label': 'Voucher Pro',
          'course_codes_csv':
              'SBT-SYS-301,SBT-SYS-302,SBT-SYS-402,SBT-SEC-501,SBT-SEC-601',
          'badge_color_hex': 'B45309',
        },
      ];

  static List<Map<String, Object?>> getVouchers() => [
        {
          'voucher_code': 'DEVPRO88',
          'package_code': 'PKG-SE-PRO',
          'is_redeemed': 0,
          'redeemed_by_email': '',
        },
        {
          'voucher_code': 'AIHOTS99',
          'package_code': 'PKG-AI-PRO',
          'is_redeemed': 0,
          'redeemed_by_email': '',
        },
        {
          'voucher_code': 'CYBER777',
          'package_code': 'PKG-CYBER-PRO',
          'is_redeemed': 0,
          'redeemed_by_email': '',
        },
      ];

  /// Aturan kuis standar EdTech (proporsi Dasar/Menengah/HOTS, bobot nilai, mode latihan/ujian, waktu & KKM)
  static List<Map<String, Object?>> getCourseQuizRules() {
    return getCourses().map((course) {
      final code = course['course_code'] as String;
      final semester = course['semester'] as int;

      // Skema bertingkat sesuai jenjang semester:
      // Sem 1-2: 5 soal (2 Dasar, 2 Menengah, 1 HOTS) | 5 menit (300 dtk) | KKM 70
      // Sem 3-4: 7 soal (2 Dasar, 3 Menengah, 2 HOTS) | 8 menit (480 dtk) | KKM 75
      // Sem 5-6: 10 soal (3 Dasar, 4 Menengah, 3 HOTS) | 12 menit (720 dtk) | KKM 80
      final int questionCount = semester <= 2 ? 5 : (semester <= 4 ? 7 : 10);
      final int quotaDasar = semester <= 2 ? 2 : (semester <= 4 ? 2 : 3);
      final int quotaMenengah = semester <= 2 ? 2 : (semester <= 4 ? 3 : 4);
      final int quotaHots = semester <= 2 ? 1 : (semester <= 4 ? 2 : 3);
      final int durationSeconds =
          semester <= 2 ? 300 : (semester <= 4 ? 480 : 720);
      final int passingScore = semester <= 2 ? 70 : (semester <= 4 ? 75 : 80);

      return <String, Object?>{
        'course_code': code,
        'question_count': questionCount,
        'quota_dasar': quotaDasar,
        'quota_menengah': quotaMenengah,
        'quota_hots': quotaHots,
        'weight_dasar': 10,
        'weight_menengah': 15,
        'weight_hots': 25,
        'duration_seconds': durationSeconds,
        'passing_score': passingScore,
        'default_mode': 'practice', // 'practice' atau 'exam'
        'allow_mode_switch': 1, // 1 = mahasiswa bisa pilih Latihan atau Ujian
        'avoid_repeat': 1, // 1 = prioritaskan soal yang belum dikuasai
        'shuffle_options': 1, // 1 = acak urutan pilihan A, B, C, D
        'max_attempts_per_day': 0, // 0 = bebas latihan kapan saja
      };
    }).toList();
  }

  static List<Map<String, Object?>> getModules() => [
        {
          'course_code': 'SBT-LIT-101',
          'title': 'Mengenal Cara Kerja Komputer & Keamanan Akun Keluarga',
          'summary':
              'Panduan ramah pemula memahami input-proses-output serta melindungi akun dari tautan penipuan (phishing).',
          'analogy':
              'Bayangkan komputer seperti dapur pintar: bahan mentah adalah Input, koki yang memasak adalah CPU (Proses), dan hidangan siap saji adalah Output. Sementara kata sandi adalah kunci gembok rumah Anda.',
          'content_body':
              'Setiap perangkat digital bekerja melalui tiga tahap utama: Input (masukan seperti sentuhan layar), Process (pengolahan oleh prosesor), dan Output (tampilan di layar atau suara). Untuk keamanan digital keluarga, selalu gunakan kombinasi kata sandi minimal 8 karakter dan jangan pernah membagikan kode OTP kepada siapa pun.',
          'code_snippet': '''// Contoh Simulasi Validasi Panjang Kata Sandi Aman
bool cekKataSandiAman(String sandi) {
  if (sandi.length >= 8) {
    return true; // Sandi cukup kuat
  }
  return false; // Terlalu pendek, mudah ditebak
}''',
          'code_language': 'dart',
          'difficulty': 'Dasar',
          'estimated_minutes': 6,
        },
        {
          'course_code': 'SBT-ALG-101',
          'title': 'Logika Percabangan & Perulangan dalam Algoritma',
          'summary':
              'Memahami cara komputer mengambil keputusan (if-else) dan mengulang tugas secara otomatis (loop).',
          'analogy':
              'Percabangan mirip lampu lalu lintas: jika lampu merah maka berhenti, jika hijau maka jalan. Perulangan mirip mesin cuci yang memutar pakaian sebanyak 10 kali putaran sebelum berhenti.',
          'content_body':
              'Algoritma yang baik harus memiliki langkah yang jelas, terbatas (finite), dan efektif. Struktur kontrol percabangan memilih jalur eksekusi berdasarkan kondisi boolean (benar/salah), sedangkan perulangan (for/while) mengeksekusi blok kode berulang selama syarat terpenuhi.',
          'code_snippet': '''# Menghitung jumlah bilangan genap dari 1 sampai 6
total = 0
for angka in range(1, 7):
    if angka % 2 == 0:
        total += angka
print("Total Genap:", total)  # Output: 12''',
          'code_language': 'python',
          'difficulty': 'Dasar',
          'estimated_minutes': 8,
        },
        {
          'course_code': 'SBT-ALG-102',
          'title': 'Fungsi, Parameter, dan Pengembalian Nilai (Return)',
          'summary':
              'Memecah program besar menjadi modul-modul fungsi kecil yang mudah diuji dan digunakan ulang.',
          'analogy':
              'Fungsi seperti mesin pembuat jus: Anda memasukkan buah (parameter), mesin memprosesnya di dalam, lalu mengeluarkan segelas jus (nilai return).',
          'content_body':
              'Dalam Fundamental Programming, fungsi menghindari duplikasi kode (prinsip DRY - Don\'t Repeat Yourself). Parameter menjadi pintu masuk data ke dalam fungsi, sedangkan kata kunci return mengirimkan hasil kalkulasi kembali ke pemanggil fungsi.',
          'code_snippet': '''int hitungLuasPersegiPanjang(int panjang, int lebar) {
  int hasil = panjang * lebar;
  return hasil;
}

void main() {
  print(hitungLuasPersegiPanjang(5, 4)); // Output: 20
}''',
          'code_language': 'dart',
          'difficulty': 'Dasar',
          'estimated_minutes': 7,
        },
        {
          'course_code': 'SBT-ALG-201',
          'title': 'Stack (LIFO) vs Queue (FIFO) pada Struktur Data',
          'summary':
              'Perbedaan mendasar prinsip tumpukan dan antrean beserta kompleksitas operasinya.',
          'analogy':
              'Stack seperti tumpukan piring di kantin: piring yang paling terakhir ditaruh di atas akan diambil pertama kali (Last-In First-Out). Queue seperti antrean loket tiket: yang datang lebih dulu dilayani lebih dulu (First-In First-Out).',
          'content_body':
              'Stack digunakan pada fitur Undo/Redo editor teks dan pemanggilan rekursi fungsi (Call Stack) dengan operasi utama push() dan pop(). Queue digunakan pada penjadwalan proses CPU dan antrean printer dengan operasi enqueue() dan dequeue().',
          'code_snippet': '''# Simulasi Stack menggunakan List Python
stack = []
stack.append("Halaman A")
stack.append("Halaman B")
stack.append("Halaman C")
terakhir = stack.pop()  # Mengambil "Halaman C"
print("Kembali dari:", terakhir)''',
          'code_language': 'python',
          'difficulty': 'Menengah',
          'estimated_minutes': 9,
        },
        {
          'course_code': 'SBT-RPL-201',
          'title': 'Kunci Primer (PK), Foreign Key (FK) & Kueri JOIN SQL',
          'summary':
              'Menghubungkan tabel relasional secara konsisten tanpa duplikasi data.',
          'analogy':
              'Primary Key adalah NIK pada KTP yang unik untuk tiap orang. Foreign Key adalah nomor NIK yang dicatat di buku tabungan bank untuk merujuk siapa pemilik rekening tersebut.',
          'content_body':
              'Basis data relasional menjaga integritas referensial menggunakan Primary Key dan Foreign Key. Untuk menggabungkan informasi dari dua tabel yang saling berelasi, digunakan klausa INNER JOIN atau LEFT JOIN.',
          'code_snippet': '''SELECT m.nama_mahasiswa, k.nama_kelas
FROM mahasiswa m
INNER JOIN kelas k ON m.kode_kelas = k.kode_kelas
WHERE k.semester = 2;''',
          'code_language': 'sql',
          'difficulty': 'Dasar',
          'estimated_minutes': 8,
        },
        {
          'course_code': 'SBT-RPL-202',
          'title': 'Arsitektur Request-Response HTTP & RESTful JSON API',
          'summary':
              'Bagaimana aplikasi web dan mobile bertukar data dengan server menggunakan metode HTTP.',
          'analogy':
              'REST API seperti pelayan restoran: aplikasi Anda (pelanggan) memesan menu lewat pelayan (Request), dapur (Server) menyiapkan data, lalu pelayan mengantar hidangan (Response JSON).',
          'content_body':
              'Komunikasi web modern memisahkan front-end dan back-end menggunakan protokol HTTP dengan metode standar: GET untuk membaca data, POST untuk menambah data baru, PUT/PATCH untuk memperbarui, dan DELETE untuk menghapus.',
          'code_snippet': '''// Contoh Fetch Data JSON di JavaScript
async function ambilJadwal() {
  const res = await fetch('https://api.ranah.id/v1/jadwal');
  const data = await res.json();
  console.log("Jumlah jadwal:", data.length);
}''',
          'code_language': 'javascript',
          'difficulty': 'Menengah',
          'estimated_minutes': 8,
        },
        {
          'course_code': 'SBT-ALG-301',
          'title': 'Empat Pilar OOP: Encapsulation, Inheritance, Polymorphism, Abstraction',
          'summary':
              'Membangun kode modular berorientasi objek yang mudah dipelihara dalam skala besar.',
          'analogy':
              'Class adalah cetak biru (denah) rumah, sedangkan Object adalah rumah fisik yang dibangun dari denah tersebut. Satu denah bisa menghasilkan banyak rumah dengan warna cat berbeda.',
          'content_body':
              'Encapsulation membungkus atribut sensitif agar hanya bisa diakses melalui method terkontrol. Inheritance memungkinkan class anak mewarisi sifat class induk, dan Polymorphism memungkinkan satu method memiliki perilaku berbeda pada tiap subclass.',
          'code_snippet': '''class AkunKampus {
  String nama;
  AkunKampus(this.nama);
  String peran() => "Peserta Umum";
}

class DosenPengampu extends AkunKampus {
  DosenPengampu(super.nama);
  @override
  String peran() => "Dosen & Kurator Soal";
}''',
          'code_language': 'dart',
          'difficulty': 'Menengah',
          'estimated_minutes': 10,
        },
        {
          'course_code': 'SBT-SYS-301',
          'title': 'Model Referensi TCP/IP & Subnetting IPv4 Dasar',
          'summary':
              'Memahami perjalanan paket data dari perangkat hingga ke server tujuan.',
          'analogy':
              'Alamat IP seperti alamat rumah lengkap dengan kode pos, sedangkan Nomor Port (seperti :80 atau :443) adalah nomor kamar spesifik di dalam gedung tersebut.',
          'content_body':
              'Model TCP/IP memiliki 4 lapisan utama: Network Access, Internet (IP), Transport (TCP/UDP), dan Application (HTTP/DNS). TCP menjamin pengiriman data andal dengan 3-way handshake, sementara UDP mengutamakan kecepatan rendah latensi.',
          'code_snippet': '''# Subnetting CIDR /24
# Network ID : 192.168.10.0
# Subnet Mask: 255.255.255.0
# Host Valid : 192.168.10.1 s/d 192.168.10.254 (254 Host)
# Broadcast  : 192.168.10.255''',
          'code_language': 'bash',
          'difficulty': 'Menengah',
          'estimated_minutes': 9,
        },
        {
          'course_code': 'SBT-RPL-401',
          'title': 'SDLC Agile Scrum & Spesifikasi Kebutuhan Perangkat Lunak (SRS)',
          'summary':
              'Merancang kebutuhan fungsional dan nonfungsional sebelum menulis kode produksi.',
          'analogy':
              'Membuat aplikasi tanpa SRS ibarat membangun gedung bertingkat tanpa gambar arsitek: tembok mudah dibongkar pasang dan biaya membengkak.',
          'content_body':
              'Dokumen SRS memisahkan Kebutuhan Fungsional (apa yang dilakukan sistem, seperti fitur login dan booking) dengan Kebutuhan Nonfungsional (kualitas sistem seperti kecepatan respons < 2 detik dan enkripsi keamanan).',
          'code_snippet': '''// Contoh Acceptance Criteria (Gherkin Style)
Scenario: Anti-Bentrok Jadwal Booking
  Given Slot pukul 10:00 pada Kapster A sudah dipesan
  When Pelanggan lain memilih jam dan kapster yang sama
  Then Sistem menolak pesanan dan menampilkan peringatan slot penuh''',
          'code_language': 'gherkin',
          'difficulty': 'Menengah',
          'estimated_minutes': 8,
        },
        {
          'course_code': 'SBT-RPL-503',
          'title': 'State Management Provider pada Aplikasi Flutter',
          'summary':
              'Mengelola perubahan data antarmuka secara reaktif tanpa memperlambat performa render widget.',
          'analogy':
              'Provider seperti pengeras suara pengumuman di kampus: begitu ada informasi baru (notifyListeners), hanya mahasiswa di kelas terkait (Consumer) yang langsung memperbarui catatannya.',
          'content_body':
              'Dalam arsitektur Flutter modern, logika bisnis dipisahkan dari lapisan UI menggunakan ChangeNotifier. Ketika state berubah dan notifyListeners() dipanggil, widget yang mendengarkan otomatis melakukan rebuild secara efisien.',
          'code_snippet': '''class CounterProvider extends ChangeNotifier {
  int _skor = 0;
  int get skor => _skor;

  void tambahSkor(int poin) {
    _skor += poin;
    notifyListeners(); // Memicu pembaruan UI
  }
}''',
          'code_language': 'dart',
          'difficulty': 'HOTS',
          'estimated_minutes': 10,
        },
        {
          'course_code': 'SBT-SEC-501',
          'title': 'Enkripsi Simetris, Asimetris & Hashing Kata Sandi',
          'summary':
              'Mengapa kata sandi tidak boleh dienkripsi dua arah, melainkan wajib di-hash satu arah.',
          'analogy':
              'Enkripsi seperti brankas yang bisa dikunci dan dibuka kembali dengan kunci. Hashing seperti mesin penghancur kertas: dokumen bisa dihancurkan menjadi potongan unik, tetapi tidak bisa disusun kembali menjadi kertas utuh.',
          'content_body':
              'Fungsi hash kriptografis (seperti SHA-256 atau bcrypt) bersifat satu arah dan deterministik. Untuk menyimpan kata sandi pengguna di database, wajib digunakan salt unik agar kebal terhadap serangan Rainbow Table.',
          'code_snippet': '''import hashlib

sandi = "RahasiaKampus2026"
digest = hashlib.sha256(sandi.encode()).hexdigest()
print("SHA-256:", digest[:24] + "...")''',
          'code_language': 'python',
          'difficulty': 'HOTS',
          'estimated_minutes': 9,
        },
        {
          'course_code': 'SBT-DSA-601',
          'title': 'Alur Supervised Learning & Evaluasi Confusion Matrix',
          'summary':
              'Memahami pembagian data latih-uji serta membaca metrik Precision, Recall, dan F1-Score.',
          'analogy':
              'Data latih (Training Set) adalah latihan soal sebelum ujian, sedangkan Data uji (Testing Set) adalah soal ujian sesungguhnya yang belum pernah dilihat siswa sebelumnya.',
          'content_body':
              'Dalam klasifikasi Machine Learning, akurasi saja sering menipu pada data tidak seimbang (imbalanced dataset). Oleh karena itu digunakan Precision (ketepatan prediksi positif) dan Recall (cakupan deteksi kelas positif aktual).',
          'code_snippet': '''# Menghitung Akurasi Sederhana dari Confusion Matrix
TP, TN, FP, FN = 45, 40, 5, 10
akurasi = (TP + TN) / (TP + TN + FP + FN)
print(f"Akurasi Model: {akurasi * 100:.1f}%")  # Output: 85.0%''',
          'code_language': 'python',
          'difficulty': 'HOTS',
          'estimated_minutes': 11,
        },
      ];

  static List<Map<String, Object?>> getQuestions() => [
        // 1-3: SBT-LIT-101 (Literasi Digital)
        {
          'course_code': 'SBT-LIT-101',
          'question_type': 'Konsep',
          'difficulty': 'Dasar',
          'question_text':
              'Urutan siklus kerja dasar pada setiap perangkat komputer dan ponsel pintar yang benar adalah...',
          'code_block': '',
          'option_a': 'Output -> Process -> Input',
          'option_b': 'Input -> Process -> Output',
          'option_c': 'Process -> Output -> Input',
          'option_d': 'Storage -> Output -> Input',
          'correct_option': 'B',
          'explanation':
              'Komputer menerima masukan data (Input), mengolahnya di prosesor (Process), lalu menampilkan hasilnya kepada pengguna (Output).',
          'is_published': 1,
        },
        {
          'course_code': 'SBT-LIT-101',
          'question_type': 'Studi Kasus',
          'difficulty': 'Dasar',
          'question_text':
              'Ibu Rina menerima pesan WhatsApp berisi tautan file APK undangan pernikahan dari nomor tidak dikenal. Langkah paling aman yang harus dilakukan adalah...',
          'code_block': '',
          'option_a': 'Langsung mengunduh dan memasang file APK tersebut',
          'option_b': 'Meneruskan tautan ke grup keluarga agar dicek bersama',
          'option_c': 'Mengabaikan, tidak mengklik tautan, dan menghapus pesan tersebut',
          'option_d': 'Memasukkan PIN mobile banking untuk memverifikasi pengirim',
          'correct_option': 'C',
          'explanation':
              'File .apk dari sumber tidak dikenal sering disisipi malware pencuri SMS/OTP perbankan (sniffer). Jangan pernah mengunduh atau membukanya.',
          'is_published': 1,
        },
        {
          'course_code': 'SBT-LIT-101',
          'question_type': 'Code Tracing',
          'difficulty': 'Menengah',
          'question_text':
              'Perhatikan fungsi validasi kata sandi berikut. Nilai apa yang dikembalikan jika dipanggil cekSandi("sbt26")?',
          'code_block': '''bool cekSandi(String sandi) {
  return sandi.length >= 8;
}''',
          'option_a': 'true',
          'option_b': 'false',
          'option_c': '5',
          'option_d': 'Error kompilasi',
          'correct_option': 'B',
          'explanation':
              'String "sbt26" hanya memiliki panjang 5 karakter (kurang dari 8), sehingga ekspresi sandi.length >= 8 bernilai false.',
          'is_published': 1,
        },
        // 4-8: SBT-ALG-101 (Algoritma Pemrograman - 5 soal lengkap Dasar/Menengah/HOTS)
        {
          'course_code': 'SBT-ALG-101',
          'question_type': 'Code Tracing',
          'difficulty': 'Dasar',
          'question_text':
              'Berapa output akhir yang dicetak oleh potongan kode Python berikut?',
          'code_block': '''total = 0
for i in range(1, 6):
    if i % 2 == 1:
        total = total + i
print(total)''',
          'option_a': '6',
          'option_b': '9',
          'option_c': '15',
          'option_d': '10',
          'correct_option': 'B',
          'explanation':
              'range(1, 6) menghasilkan angka 1, 2, 3, 4, 5. Kondisi i % 2 == 1 menyaring bilangan ganjil yaitu 1, 3, dan 5. Jumlahnya adalah 1 + 3 + 5 = 9.',
          'is_published': 1,
        },
        {
          'course_code': 'SBT-ALG-101',
          'question_type': 'Konsep',
          'difficulty': 'Dasar',
          'question_text':
              'Simbol bangun ruang belah ketupat (diamond) pada diagram alir (Flowchart) berfungsi untuk merepresentasikan...',
          'code_block': '',
          'option_a': 'Proses perhitungan aritmatika',
          'option_b': 'Input dan Output data',
          'option_c': 'Pengambilan keputusan / percabangan kondisi',
          'option_d': 'Titik mulai dan berakhirnya program',
          'correct_option': 'C',
          'explanation':
              'Simbol belah ketupat (Decision) digunakan untuk menguji kondisi logika yang menghasilkan cabang Ya (True) atau Tidak (False).',
          'is_published': 1,
        },
        {
          'course_code': 'SBT-ALG-101',
          'question_type': 'Code Tracing',
          'difficulty': 'Menengah',
          'question_text':
              'Apa keluaran dari perulangan while berikut ini?',
          'code_block': '''int x = 2;
while (x < 10) {
  x = x * 2;
}
print(x);''',
          'option_a': '8',
          'option_b': '10',
          'option_c': '16',
          'option_d': '32',
          'correct_option': 'C',
          'explanation':
              'Iterasi 1: x = 4 (< 10). Iterasi 2: x = 8 (< 10). Iterasi 3: x = 16 (tidak < 10, loop berhenti). Nilai akhir x adalah 16.',
          'is_published': 1,
        },
        {
          'course_code': 'SBT-ALG-101',
          'question_type': 'Studi Kasus',
          'difficulty': 'Menengah',
          'question_text':
              'Sebuah sistem parkir menerapkan tarif Rp3.000 untuk 2 jam pertama dan Rp1.500 untuk setiap jam berikutnya. Jika kendaraan parkir selama 5 jam, berapa total biaya yang dihitung algoritma?',
          'code_block': '',
          'option_a': 'Rp6.000',
          'option_b': 'Rp7.500',
          'option_c': 'Rp9.000',
          'option_d': 'Rp10.500',
          'correct_option': 'B',
          'explanation':
              '2 jam pertama = Rp3.000. Sisa waktu = 5 - 2 = 3 jam x Rp1.500 = Rp4.500. Total biaya = Rp3.000 + Rp4.500 = Rp7.500.',
          'is_published': 1,
        },
        {
          'course_code': 'SBT-ALG-101',
          'question_type': 'Code Tracing',
          'difficulty': 'HOTS',
          'question_text':
              'Perhatikan algoritma pertukaran nilai dua variabel tanpa variabel bantuan berikut. Jika awalnya a = 7 dan b = 3, berapa nilai (a, b) setelah baris ketiga?',
          'code_block': '''a = a + b
b = a - b
a = a - b''',
          'option_a': '(7, 3)',
          'option_b': '(3, 7)',
          'option_c': '(10, 4)',
          'option_d': '(4, 3)',
          'correct_option': 'B',
          'explanation':
              'Baris 1: a = 7 + 3 = 10. Baris 2: b = 10 - 3 = 7. Baris 3: a = 10 - 7 = 3. Kedua nilai berhasil tertukar menjadi (3, 7).',
          'is_published': 1,
        },
        // 9-12: SBT-ALG-102 (Fundamental Programming)
        {
          'course_code': 'SBT-ALG-102',
          'question_type': 'Code Tracing',
          'difficulty': 'Dasar',
          'question_text':
              'Perhatikan fungsi rekursif berikut. Berapakah hasil dari hitung(4)?',
          'code_block': '''int hitung(int n) {
  if (n <= 1) return 1;
  return n + hitung(n - 1);
}''',
          'option_a': '4',
          'option_b': '10',
          'option_c': '24',
          'option_d': '6',
          'correct_option': 'B',
          'explanation':
              'hitung(4) = 4 + hitung(3) = 4 + 3 + hitung(2) = 4 + 3 + 2 + 1 = 10.',
          'is_published': 1,
        },
        {
          'course_code': 'SBT-ALG-102',
          'question_type': 'Konsep',
          'difficulty': 'Dasar',
          'question_text':
              'Perbedaan utama antara tipe data Array/List statis dan Set adalah...',
          'code_block': '',
          'option_a': 'Set tidak dapat menyimpan angka',
          'option_b': 'Set secara otomatis mencegah adanya elemen duplikat',
          'option_c': 'Array tidak memiliki indeks elemen',
          'option_d': 'Set selalu mengurutkan huruf dari Z ke A',
          'correct_option': 'B',
          'explanation':
              'Struktur Set menjamin setiap elemen di dalamnya bersifat unik (tidak ada nilai kembar).',
          'is_published': 1,
        },
        {
          'course_code': 'SBT-ALG-102',
          'question_type': 'Code Tracing',
          'difficulty': 'Menengah',
          'question_text':
              'Apa nilai elemen pada indeks ke-2 dari list berikut setelah baris kedua dijalankan?',
          'code_block': '''data = [10, 20, 30, 40]
data[2] = data[0] + data[3]''',
          'option_a': '30',
          'option_b': '50',
          'option_c': '60',
          'option_d': '70',
          'correct_option': 'B',
          'explanation':
              'Indeks dimulai dari 0: data[0] = 10 dan data[3] = 40. Maka data[2] diisi 10 + 40 = 50.',
          'is_published': 1,
        },
        {
          'course_code': 'SBT-ALG-102',
          'question_type': 'Code Tracing',
          'difficulty': 'HOTS',
          'question_text':
              'Mengapa pemanggilan rekursi tanpa base case (kondisi berhenti) menyebabkan program crash dengan pesan Stack Overflow?',
          'code_block': '',
          'option_a': 'Karena setiap pemanggilan fungsi menyimpan frame baru di Call Stack hingga memori stack penuh',
          'option_b': 'Karena CPU otomatis mematikan Wi-Fi perangkat',
          'option_c': 'Karena tipe data integer berubah menjadi string',
          'option_d': 'Karena harddisk penuh oleh file sementara',
          'correct_option': 'A',
          'explanation':
              'Setiap pemanggilan fungsi mengalokasikan stack frame (alamat kembali & variabel lokal) di Call Stack; tanpa base case, alokasi berulang hingga batas kapasitas stack terlampaui.',
          'is_published': 1,
        },
        // 13-16: SBT-MTK-101, SBT-MTK-102, SBT-MTK-103, SBT-SYS-101
        {
          'course_code': 'SBT-MTK-101',
          'question_type': 'Konsep',
          'difficulty': 'Menengah',
          'question_text':
              'Dalam algoritma Gradient Descent pada pelatihan model AI, turunan pertama fungsi biaya (loss function) digunakan untuk...',
          'code_block': '',
          'option_a': 'Menentukan arah dan besar langkah pembaruan bobot menuju titik minimum',
          'option_b': 'Menghapus seluruh data pencilan secara acak',
          'option_c': 'Mengubah bilangan biner menjadi heksadesimal',
          'option_d': 'Menambah jumlah lapisan jaringan tanpa batas',
          'correct_option': 'A',
          'explanation':
              'Gradien (vektor turunan parsial) menunjukkan arah kenaikan tercuram, sehingga bergerak berlawanan arah gradien membawa model menuju nilai error minimum.',
          'is_published': 1,
        },
        {
          'course_code': 'SBT-MTK-102',
          'question_type': 'Studi Kasus',
          'difficulty': 'Menengah',
          'question_text':
              'Waktu respons server (dalam milidetik) tercatat: [20, 22, 21, 23, 500]. Ukuran pemusatan data mana yang paling tepat menggambarkan performa harian server tersebut?',
          'code_block': '',
          'option_a': 'Mean (Rata-rata hitung)',
          'option_b': 'Median (Nilai tengah)',
          'option_c': 'Jangkauan (Range)',
          'option_d': 'Varians populasi',
          'correct_option': 'B',
          'explanation':
              'Terdapat pencilan ekstrem (outlier) sebesar 500 ms. Median (22 ms) jauh lebih tahan terhadap outlier dibandingkan Mean (117.2 ms).',
          'is_published': 1,
        },
        {
          'course_code': 'SBT-MTK-103',
          'question_type': 'Konsep',
          'difficulty': 'Dasar',
          'question_text':
              'Syarat agar dua buah matriks A (berukuran m x n) dan matriks B (berukuran p x q) dapat dikalikan (A x B) adalah...',
          'code_block': '',
          'option_a': 'm harus sama dengan q',
          'option_b': 'n harus sama dengan p',
          'option_c': 'Kedua matriks wajib berbentuk persegi',
          'option_d': 'Determinan kedua matriks harus nol',
          'correct_option': 'B',
          'explanation':
              'Perkalian matriks A(m x n) dengan B(p x q) valid jika jumlah kolom matriks pertama (n) sama dengan jumlah baris matriks kedua (p).',
          'is_published': 1,
        },
        {
          'course_code': 'SBT-SYS-101',
          'question_type': 'Code Tracing',
          'difficulty': 'Dasar',
          'question_text':
              'Berapakah hasil konversi bilangan biner 1101 (basis 2) ke dalam sistem bilangan desimal (basis 10)?',
          'code_block': '// 1*(2^3) + 1*(2^2) + 0*(2^1) + 1*(2^0)',
          'option_a': '11',
          'option_b': '12',
          'option_c': '13',
          'option_d': '15',
          'correct_option': 'C',
          'explanation':
              '1x8 + 1x4 + 0x2 + 1x1 = 8 + 4 + 0 + 1 = 13 dalam desimal.',
          'is_published': 1,
        },
        // 17-25: Semester 2
        {
          'course_code': 'SBT-ALG-201',
          'question_type': 'Code Tracing',
          'difficulty': 'Menengah',
          'question_text':
              'Jika dilakukan urutan operasi pada struktur Stack kosong: push(10), push(20), pop(), push(30), peek(). Nilai apa yang dikembalikan oleh peek()?',
          'code_block': '',
          'option_a': '10',
          'option_b': '20',
          'option_c': '30',
          'option_d': 'Stack kosong',
          'correct_option': 'C',
          'explanation':
              'push(10) -> [10]; push(20) -> [10,20]; pop() mengeluarkan 20 -> [10]; push(30) -> [10,30]. Elemen paling atas (peek) adalah 30.',
          'is_published': 1,
        },
        {
          'course_code': 'SBT-ALG-201',
          'question_type': 'Konsep',
          'difficulty': 'HOTS',
          'question_text':
              'Berapa kompleksitas waktu rata-rata untuk pencarian data berdasarkan kunci pada struktur Hash Table yang memiliki fungsi hash baik?',
          'code_block': '',
          'option_a': 'O(1)',
          'option_b': 'O(log n)',
          'option_c': 'O(n)',
          'option_d': 'O(n log n)',
          'correct_option': 'A',
          'explanation':
              'Hash Table memetakan kunci langsung ke alamat indeks bucket sehingga pencarian rata-rata berjalan dalam waktu konstan O(1).',
          'is_published': 1,
        },
        {
          'course_code': 'SBT-ALG-201',
          'question_type': 'Code Tracing',
          'difficulty': 'HOTS',
          'question_text':
              'Pada Binary Search Tree (BST), penelusuran (traversal) manakah yang selalu menghasilkan elemen-elemen pohon terurut dari nilai terkecil hingga terbesar?',
          'code_block': '// Left -> Root -> Right',
          'option_a': 'Pre-order Traversal',
          'option_b': 'In-order Traversal',
          'option_c': 'Post-order Traversal',
          'option_d': 'Level-order Traversal',
          'correct_option': 'B',
          'explanation':
              'In-order traversal mengunjungi sub-pohon kiri (nilai lebih kecil), akar, lalu sub-pohon kanan (nilai lebih besar) sehingga menghasilkan urutan menaik.',
          'is_published': 1,
        },
        {
          'course_code': 'SBT-SYS-201',
          'question_type': 'Konsep',
          'difficulty': 'Dasar',
          'question_text':
              'Komponen di dalam CPU yang bertugas melakukan operasi aritmatika dan perbandingan logika adalah...',
          'code_block': '',
          'option_a': 'ALU (Arithmetic Logic Unit)',
          'option_b': 'DMA Controller',
          'option_c': 'BIOS ROM',
          'option_d': 'Power Supply Unit',
          'correct_option': 'A',
          'explanation':
              'ALU (Arithmetic Logic Unit) adalah bagian inti prosesor yang mengeksekusi operasi penjumlahan, pengurangan, serta gerbang logika AND/OR/XOR.',
          'is_published': 1,
        },
        {
          'course_code': 'SBT-RPL-201',
          'question_type': 'Code Tracing',
          'difficulty': 'Menengah',
          'question_text':
              'Apa fungsi klausa GROUP BY dan HAVING pada kueri SQL berikut?',
          'code_block': '''SELECT course_code, COUNT(*) AS jml_soal
FROM questions
GROUP BY course_code
HAVING COUNT(*) >= 5;''',
          'option_a': 'Menghapus mata kuliah yang memiliki kurang dari 5 soal',
          'option_b': 'Menampilkan kode mata kuliah yang memiliki minimal 5 soal terdata',
          'option_c': 'Mengurutkan soal berdasarkan abjad',
          'option_d': 'Menggabungkan tabel questions dengan tabel users',
          'correct_option': 'B',
          'explanation':
              'GROUP BY mengelompokkan baris per course_code, sedangkan HAVING menyaring hasil agregasi COUNT(*) yang nilainya >= 5.',
          'is_published': 1,
        },
        {
          'course_code': 'SBT-RPL-201',
          'question_type': 'Konsep',
          'difficulty': 'Menengah',
          'question_text':
              'Tujuan utama melakukan normalisasi tabel hingga Bentuk Normal Ketiga (3NF) pada perancangan basis data adalah...',
          'code_block': '',
          'option_a': 'Memperbanyak jumlah kolom dalam satu tabel',
          'option_b': 'Mengurangi redundansi data dan mencegah anomali insert, update, maupun delete',
          'option_c': 'Menghapus seluruh relasi Foreign Key',
          'option_d': 'Membuat ukuran file database menjadi lebih besar',
          'correct_option': 'B',
          'explanation':
              'Normalisasi 3NF menghilangkan ketergantungan transitif antar kolom non-kunci sehingga data tersimpan konsisten tanpa duplikasi.',
          'is_published': 1,
        },
        {
          'course_code': 'SBT-MTK-201',
          'question_type': 'Konsep',
          'difficulty': 'Dasar',
          'question_text':
              'Menurut Hukum De Morgan, negasi dari pernyataan logika ~(P ∧ Q) ekuivalen dengan...',
          'code_block': '',
          'option_a': '~P ∧ ~Q',
          'option_b': '~P ∨ ~Q',
          'option_c': 'P ∨ Q',
          'option_d': 'P → Q',
          'correct_option': 'B',
          'explanation':
              'Hukum De Morgan menyatakan negasi dari konjungsi ~(P ∧ Q) sama dengan disjungsi dari masing-masing negasinya (~P ∨ ~Q).',
          'is_published': 1,
        },
        {
          'course_code': 'SBT-RPL-202',
          'question_type': 'Konsep',
          'difficulty': 'Dasar',
          'question_text':
              'Kode status HTTP 201 Created pada REST API menandakan bahwa...',
          'code_block': '',
          'option_a': 'Halaman yang diminta tidak ditemukan',
          'option_b': 'Permintaan ditolak karena belum login',
          'option_c': 'Permintaan berhasil dan sumber daya baru telah dibuat di server',
          'option_d': 'Terjadi kesalahan internal pada server',
          'correct_option': 'C',
          'explanation':
              'Status 201 Created umumnya dikembalikan setelah operasi POST berhasil menyimpan data baru ke basis data server.',
          'is_published': 1,
        },
        {
          'course_code': 'SBT-RPL-202',
          'question_type': 'Code Tracing',
          'difficulty': 'Menengah',
          'question_text':
              'Perhatikan kode JavaScript berikut. Nilai apa yang akan tampil di console?',
          'code_block': '''const skor = [70, 85, 90, 60];
const lulus = skor.filter(s => s >= 80);
console.log(lulus.length);''',
          'option_a': '1',
          'option_b': '2',
          'option_c': '3',
          'option_d': '4',
          'correct_option': 'B',
          'explanation':
              'Method filter(s => s >= 80) menyaring elemen yang bernilai >= 80, yaitu [85, 90]. Panjang array lulus adalah 2.',
          'is_published': 1,
        },
        {
          'course_code': 'SBT-MTK-202',
          'question_type': 'Konsep',
          'difficulty': 'Menengah',
          'question_text':
              'Sebuah graf tak berarah terhubung dengan 7 simpul (vertex) memiliki pohon rentang (Spanning Tree). Berapa jumlah sisi (edge) pada pohon rentang tersebut?',
          'code_block': '',
          'option_a': '5',
          'option_b': '6',
          'option_c': '7',
          'option_d': '8',
          'correct_option': 'B',
          'explanation':
              'Setiap pohon (tree) dengan n simpul selalu memiliki tepat n - 1 sisi. Jadi untuk 7 simpul, jumlah sisinya adalah 7 - 1 = 6.',
          'is_published': 1,
        },
        // 26-33: Semester 3
        {
          'course_code': 'SBT-ALG-301',
          'question_type': 'Code Tracing',
          'difficulty': 'Menengah',
          'question_text':
              'Perhatikan kode Dart berikut. Apa output yang dicetak saat fungsi main dijalankan?',
          'code_block': '''class Hewan {
  String suara() => "...";
}
class Kucing extends Hewan {
  @override
  String suara() => "Meong";
}
void main() {
  Hewan h = Kucing();
  print(h.suara());
}''',
          'option_a': '...',
          'option_b': 'Meong',
          'option_c': 'null',
          'option_d': 'Error tipe data',
          'correct_option': 'B',
          'explanation':
              'Ini adalah penerapan Runtime Polymorphism (Method Overriding). Meskipun tipe referensinya Hewan, objek aktualnya adalah Kucing sehingga method suara() milik Kucing yang dipanggil.',
          'is_published': 1,
        },
        {
          'course_code': 'SBT-ALG-301',
          'question_type': 'Konsep',
          'difficulty': 'HOTS',
          'question_text':
              'Prinsip "S" dalam akronim SOLID pada desain berorientasi objek adalah Single Responsibility Principle, yang berarti...',
          'code_block': '',
          'option_a': 'Satu aplikasi hanya boleh memiliki satu class utama',
          'option_b': 'Setiap class hanya boleh memiliki satu tanggung jawab atau satu alasan untuk berubah',
          'option_c': 'Semua variabel harus bersifat private',
          'option_d': 'Class induk tidak boleh diturunkan lebih dari satu kali',
          'correct_option': 'B',
          'explanation':
              'Single Responsibility Principle menjaga class tetap fokus (misalnya memisahkan class koneksi database dari class tampilan UI).',
          'is_published': 1,
        },
        {
          'course_code': 'SBT-SYS-301',
          'question_type': 'Konsep',
          'difficulty': 'Menengah',
          'question_text':
              'Protokol lapisan Transport mana yang bersifat connectionless tanpa jaminan pengiriman ulang paket, sehingga cocok untuk live streaming video dan game online?',
          'code_block': '',
          'option_a': 'TCP',
          'option_b': 'UDP',
          'option_c': 'FTP',
          'option_d': 'SMTP',
          'correct_option': 'B',
          'explanation':
              'UDP (User Datagram Protocol) tidak melakukan 3-way handshake maupun retransmission sehingga latensinya sangat rendah.',
          'is_published': 1,
        },
        {
          'course_code': 'SBT-SYS-301',
          'question_type': 'Studi Kasus',
          'difficulty': 'HOTS',
          'question_text':
              'Seorang mahasiswa dapat melakukan ping ke alamat IP 8.8.8.8 dengan lancar, tetapi gagal membuka situs google.com di browser. Layanan jaringan mana yang kemungkinan bermasalah?',
          'code_block': '',
          'option_a': 'DNS (Domain Name System)',
          'option_b': 'Kabel LAN fisik terputus',
          'option_c': 'Kartu grafis (GPU)',
          'option_d': 'Baterai CMOS',
          'correct_option': 'A',
          'explanation':
              'Koneksi ke IP publik (8.8.8.8) berhasil, artinya jalur internet aktif. Kegagalan menerjemahkan nama domain (google.com) ke IP menunjukkan gangguan pada DNS.',
          'is_published': 1,
        },
        {
          'course_code': 'SBT-SYS-302',
          'question_type': 'Konsep',
          'difficulty': 'HOTS',
          'question_text':
              'Empat kondisi Coffman yang harus terpenuhi secara bersamaan agar terjadi Deadlock pada sistem operasi adalah...',
          'code_block': '',
          'option_a': 'Mutual Exclusion, Hold and Wait, No Preemption, Circular Wait',
          'option_b': 'Paging, Segmentation, Caching, Swapping',
          'option_c': 'Fork, Exec, Wait, Exit',
          'option_d': 'First-Fit, Best-Fit, Worst-Fit, Next-Fit',
          'correct_option': 'A',
          'explanation':
              'Deadlock terjadi jika sumber daya eksklusif dipegang sambil menunggu sumber daya lain secara melingkar tanpa bisa direbut paksa.',
          'is_published': 1,
        },
        {
          'course_code': 'SBT-SYS-302',
          'question_type': 'Konsep',
          'difficulty': 'Menengah',
          'question_text':
              'Algoritma penjadwalan CPU Round Robin menggunakan parameter waktu kecil tetap yang disebut...',
          'code_block': '',
          'option_a': 'Time Quantum (Time Slice)',
          'option_b': 'Seek Time',
          'option_c': 'Baud Rate',
          'option_d': 'Frame Buffer',
          'correct_option': 'A',
          'explanation':
              'Round Robin membagi waktu eksekusi CPU secara adil bergantian berdasarkan jatah Time Quantum tertentu.',
          'is_published': 1,
        },
        {
          'course_code': 'SBT-ALG-302',
          'question_type': 'Code Tracing',
          'difficulty': 'Menengah',
          'question_text':
              'Berapa kompleksitas waktu Big-O dari potongan kode bersarang berikut?',
          'code_block': '''for (int i = 0; i < n; i++) {
  for (int j = 0; j < n; j++) {
    print(i + j);
  }
}''',
          'option_a': 'O(n)',
          'option_b': 'O(log n)',
          'option_c': 'O(n^2)',
          'option_d': 'O(2^n)',
          'correct_option': 'C',
          'explanation':
              'Perulangan luar berjalan sebanyak n kali dan untuk setiap iterasinya perulangan dalam juga berjalan n kali, menghasilkan n x n = O(n^2).',
          'is_published': 1,
        },
        {
          'course_code': 'SBT-DSA-301',
          'question_type': 'Konsep',
          'difficulty': 'Menengah',
          'question_text':
              'Algoritma pencarian rute terpendek A* (A-Star) menghitung nilai evaluasi setiap simpul menggunakan rumus...',
          'code_block': 'f(n) = g(n) + h(n)',
          'option_a': 'Biaya dari awal ke simpul n ditambah estimasi heuristik dari n ke tujuan',
          'option_b': 'Jumlah seluruh simpul dikurangi kedalaman pohon',
          'option_c': 'Probabilitas acak dikali jumlah cabang',
          'option_d': 'Waktu eksekusi CPU dibagi kapasitas RAM',
          'correct_option': 'A',
          'explanation':
              'g(n) adalah biaya aktual dari titik awal ke simpul n, dan h(n) adalah estimasi biaya heuristik dari n ke titik tujuan.',
          'is_published': 1,
        },
        // 34-42: Semester 4
        {
          'course_code': 'SBT-RPL-401',
          'question_type': 'Studi Kasus',
          'difficulty': 'Menengah',
          'question_text':
              'Dalam dokumen SRS aplikasi SobatTI, pernyataan "Halaman beranda harus termuat dalam waktu kurang dari 1,5 detik pada perangkat mobile" termasuk kategori...',
          'code_block': '',
          'option_a': 'Kebutuhan Fungsional (Functional Requirement)',
          'option_b': 'Kebutuhan Nonfungsional (Non-Functional Requirement)',
          'option_c': 'Actor Use Case',
          'option_d': 'Kamus Data Fisik',
          'correct_option': 'B',
          'explanation':
              'Kecepatan respons dan performa sistem merupakan batasan kualitas operasional sehingga dikategorikan sebagai Kebutuhan Nonfungsional.',
          'is_published': 1,
        },
        {
          'course_code': 'SBT-RPL-401',
          'question_type': 'Konsep',
          'difficulty': 'HOTS',
          'question_text':
              'Pada Use Case Diagram UML, hubungan «include» dari Use Case "Buat Booking" menuju "Cek Ketersediaan Slot" berarti...',
          'code_block': '',
          'option_a': 'Cek Ketersediaan Slot wajib selalu dieksekusi setiap kali Buat Booking dijalankan',
          'option_b': 'Cek Ketersediaan Slot bersifat opsional dan jarang dijalankan',
          'option_c': 'Kedua Use Case tidak memiliki hubungan fungsional',
          'option_d': 'Actor Admin tidak boleh menjalankan Use Case tersebut',
          'correct_option': 'A',
          'explanation':
              'Relasi «include» menunjukkan sub-proses wajib yang selalu menjadi bagian tak terpisahkan dari proses utama.',
          'is_published': 1,
        },
        {
          'course_code': 'SBT-DSA-401',
          'question_type': 'Konsep',
          'difficulty': 'Dasar',
          'question_text':
              'Pada citra digital 8-bit grayscale, rentang nilai intensitas kecerahan untuk setiap piksel adalah...',
          'code_block': '',
          'option_a': '0 sampai 1',
          'option_b': '0 sampai 127',
          'option_c': '0 sampai 255',
          'option_d': '1 sampai 1024',
          'correct_option': 'C',
          'explanation':
              '2^8 = 256 tingkat keabuan, dimulai dari 0 (hitam pekat) hingga 255 (putih terang).',
          'is_published': 1,
        },
        {
          'course_code': 'SBT-RPL-402',
          'question_type': 'Studi Kasus',
          'difficulty': 'Dasar',
          'question_text':
              'Mengapa tombol interaktif pada mode aksesibilitas ramah pemula & lansia disarankan memiliki tinggi minimal 54dp serta disertai label teks di samping ikon?',
          'code_block': '',
          'option_a': 'Agar ukuran file aplikasi menjadi lebih besar',
          'option_b': 'Mengurangi kesalahan sentuh (fat-finger error) dan mencegah kebingungan makna ikon abstrak',
          'option_c': 'Karena aturan wajib dari compiler Dart',
          'option_d': 'Supaya layar lebih cepat redup',
          'correct_option': 'B',
          'explanation':
              'Sesuai Hukum Fitts dan prinsip aksesibilitas universal, area target sentuh yang luas dan label eksplisit menurunkan beban kognitif pengguna pemula.',
          'is_published': 1,
        },
        {
          'course_code': 'SBT-ALG-401',
          'question_type': 'Konsep',
          'difficulty': 'HOTS',
          'question_text':
              'Perbedaan utama antara pendekatan Dynamic Programming (DP) dan Divide & Conquer adalah...',
          'code_block': '',
          'option_a': 'DP menyimpan hasil sub-masalah yang tumpang tindih (memoization/tabulation) agar tidak dihitung ulang',
          'option_b': 'DP tidak pernah menggunakan rekursi maupun tabel',
          'option_c': 'Divide & Conquer selalu menghasilkan kompleksitas O(1)',
          'option_d': 'DP hanya berlaku untuk pengurutan angka',
          'correct_option': 'A',
          'explanation':
              'Dynamic Programming menyelesaikan sub-masalah yang saling tumpang tindih (overlapping subproblems) sekali saja lalu menyimpan hasilnya.',
          'is_published': 1,
        },
        {
          'course_code': 'SBT-DSA-402',
          'question_type': 'Code Tracing',
          'difficulty': 'Menengah',
          'question_text':
              'Pada pustaka Pandas Python, perintah df.dropna(subset=["nilai"]) bertujuan untuk...',
          'code_block': '',
          'option_a': 'Mengisi seluruh nilai kosong dengan angka 0',
          'option_b': 'Menghapus baris yang memiliki nilai kosong (NaN/Null) pada kolom "nilai"',
          'option_c': 'Menghapus kolom "nilai" secara permanen',
          'option_d': 'Mengurutkan tabel berdasarkan kolom "nilai"',
          'correct_option': 'B',
          'explanation':
              'Method dropna(subset=...) membuang baris-baris yang memiliki missing value pada kolom yang ditentukan.',
          'is_published': 1,
        },
        {
          'course_code': 'SBT-DSA-402',
          'question_type': 'Konsep',
          'difficulty': 'Dasar',
          'question_text':
              'Tahapan dalam siklus Data Science yang menghabiskan porsi waktu paling besar untuk membersihkan data duplikat, format tanggal tidak seragam, dan nilai kosong disebut...',
          'code_block': '',
          'option_a': 'Data Cleaning & Preprocessing',
          'option_b': 'Model Deployment',
          'option_c': 'Hardware Assembly',
          'option_d': 'Domain Registration',
          'correct_option': 'A',
          'explanation':
              'Data Cleaning memastikan kualitas masukan data sebelum dianalisis atau dilatih menjadi model pembelajaran mesin.',
          'is_published': 1,
        },
        {
          'course_code': 'SBT-SYS-401',
          'question_type': 'Konsep',
          'difficulty': 'HOTS',
          'question_text':
              'Dalam komputasi paralel, kondisi ketika dua atau lebih thread mengakses dan mengubah variabel bersama secara bersamaan tanpa sinkronisasi sehingga hasil akhirnya tidak menentu disebut...',
          'code_block': '',
          'option_a': 'Race Condition',
          'option_b': 'Load Balancing',
          'option_c': 'Garbage Collection',
          'option_d': 'Cache Hit',
          'correct_option': 'A',
          'explanation':
              'Race Condition terjadi akibat urutan eksekusi thread yang saling balapan pada critical section tanpa mekanisme lock/mutex.',
          'is_published': 1,
        },
        {
          'course_code': 'SBT-SYS-402',
          'question_type': 'Code Tracing',
          'difficulty': 'Dasar',
          'question_text':
              'Pada server Linux, perintah chmod 750 script.sh memberikan hak akses kepada pemilik (owner) berupa...',
          'code_block': '',
          'option_a': 'Read dan Write saja (rw-)',
          'option_b': 'Read, Write, dan Execute (rwx)',
          'option_c': 'Read dan Execute saja (r-x)',
          'option_d': 'Hanya Execute (--x)',
          'correct_option': 'B',
          'explanation':
              'Digit pertama (7) = 4 (read) + 2 (write) + 1 (execute) = rwx untuk pemilik file.',
          'is_published': 1,
        },
        // 43-52: Semester 5
        {
          'course_code': 'SBT-LIT-501',
          'question_type': 'Studi Kasus',
          'difficulty': 'Dasar',
          'question_text':
              'Seorang pengembang aplikasi mengunduh pustaka open-source berlisensi MIT untuk proyek komersial kampusnya. Kewajiban utama yang harus dipenuhi adalah...',
          'code_block': '',
          'option_a': 'Membayar royalti tahunan sebesar 50% dari pendapatan',
          'option_b': 'Menyertakan pemberitahuan hak cipta (copyright notice) dan teks lisensi MIT asli',
          'option_c': 'Dilarang mendistribusikan aplikasi ke Play Store',
          'option_d': 'Wajib mengubah seluruh kode aplikasi menjadi domain publik',
          'correct_option': 'B',
          'explanation':
              'Lisensi MIT sangat permisif untuk penggunaan komersial selama pemberitahuan hak cipta asli tetap disertakan.',
          'is_published': 1,
        },
        {
          'course_code': 'SBT-RPL-501',
          'question_type': 'Konsep',
          'difficulty': 'Menengah',
          'question_text':
              'Tiga kendala utama (Triple Constraint) dalam manajemen proyek teknologi informasi yang saling memengaruhi adalah...',
          'code_block': '',
          'option_a': 'Scope (Ruang Lingkup), Time (Waktu), dan Cost (Biaya)',
          'option_b': 'CPU, RAM, dan Harddisk',
          'option_c': 'HTML, CSS, dan JavaScript',
          'option_d': 'Input, Proses, dan Output',
          'correct_option': 'A',
          'explanation':
              'Perubahan pada salah satu dari Scope, Time, atau Cost akan berdampak langsung pada keseimbangan mutu proyek TI.',
          'is_published': 1,
        },
        {
          'course_code': 'SBT-RPL-502',
          'question_type': 'Konsep',
          'difficulty': 'Menengah',
          'question_text':
              'Pada Data Flow Diagram (DFD), aturan validasi yang WAJIB dipenuhi adalah...',
          'code_block': '',
          'option_a': 'Entitas eksternal boleh mengirim data langsung ke entitas eksternal lain tanpa melewati proses',
          'option_b': 'Setiap aliran data harus berawal atau berakhir pada sebuah Proses',
          'option_c': 'Data store boleh terhubung langsung ke entitas eksternal',
          'option_d': 'DFD Level 0 harus memuat detail tipe data SQL',
          'correct_option': 'B',
          'explanation':
              'Dalam aturan DFD, tidak boleh ada aliran langsung antar entitas eksternal maupun dari entitas ke data store tanpa melalui proses.',
          'is_published': 1,
        },
        {
          'course_code': 'SBT-RPL-503',
          'question_type': 'Code Tracing',
          'difficulty': 'Menengah',
          'question_text':
              'Pada Flutter dengan state management Provider, apa perbedaan antara context.watch<T>() dan context.read<T>()?',
          'code_block': '',
          'option_a': 'watch() mendengarkan perubahan dan me-rebuild widget, sedangkan read() hanya membaca nilai/memanggil method sekali tanpa rebuild',
          'option_b': 'read() hanya bisa dipakai di dalam initState, sedangkan watch() untuk database',
          'option_c': 'Keduanya identik dan tidak memiliki perbedaan',
          'option_d': 'watch() menghapus provider dari memori',
          'correct_option': 'A',
          'explanation':
              'context.watch() mendaftarkan widget sebagai listener terhadap notifyListeners(), sedangkan context.read() cocok untuk event onPressed tombol.',
          'is_published': 1,
        },
        {
          'course_code': 'SBT-RPL-503',
          'question_type': 'Code Tracing',
          'difficulty': 'HOTS',
          'question_text':
              'Perhatikan potongan kode Dart berikut. Apa output yang tercetak?',
          'code_block': '''void main() {
  final daftar = ['Algoritma', 'Basis Data', 'Cloud'];
  final hasil = daftar.map((e) => e[0]).join('-');
  print(hasil);
}''',
          'option_a': 'Algoritma-Basis Data-Cloud',
          'option_b': 'A-B-C',
          'option_c': '3',
          'option_d': 'A B C',
          'correct_option': 'B',
          'explanation':
              'map((e) => e[0]) mengambil huruf pertama setiap string ("A", "B", "C"), lalu join("-") menggabungkannya menjadi "A-B-C".',
          'is_published': 1,
        },
        {
          'course_code': 'SBT-DSA-501',
          'question_type': 'Konsep',
          'difficulty': 'Menengah',
          'question_text':
              'Algoritma K-Means pada Data Mining termasuk ke dalam kategori...',
          'code_block': '',
          'option_a': 'Clustering (Pengelompokan tanpa label kelas sebelumnya)',
          'option_b': 'Regresi Linear Berganda',
          'option_c': 'Enkripsi Kunci Publik',
          'option_d': 'Kompresi Lossless',
          'correct_option': 'A',
          'explanation':
              'K-Means mengelompokkan data ke dalam K klaster berdasarkan kemiripan jarak centroid tanpa memerlukan label target.',
          'is_published': 1,
        },
        {
          'course_code': 'SBT-SEC-501',
          'question_type': 'Konsep',
          'difficulty': 'HOTS',
          'question_text':
              'Pada kriptografi asimetris (seperti RSA), jika Budi ingin mengirim pesan rahasia yang HANYA bisa dibaca oleh Ani, kunci mana yang digunakan Budi untuk mengenkripsi pesan tersebut?',
          'code_block': '',
          'option_a': 'Kunci Privat milik Budi',
          'option_b': 'Kunci Publik milik Ani',
          'option_c': 'Kunci Privat milik Ani',
          'option_d': 'Kunci Publik milik Budi',
          'correct_option': 'B',
          'explanation':
              'Pesan dienkripsi dengan Kunci Publik penerima (Ani) sehingga hanya pasangan Kunci Privat milik Ani yang mampu mendekripsinya.',
          'is_published': 1,
        },
        {
          'course_code': 'SBT-SEC-501',
          'question_type': 'Code Tracing',
          'difficulty': 'Menengah',
          'question_text':
              'Mengapa fungsi hash MD5 dan SHA-1 sudah tidak direkomendasikan untuk sertifikat digital maupun penyimpanan kata sandi modern?',
          'code_block': '',
          'option_a': 'Rentan terhadap serangan Collision (dua input berbeda menghasilkan nilai hash yang sama)',
          'option_b': 'Ukuran outputnya terlalu panjang hingga 10 Gigabyte',
          'option_c': 'Hanya bisa dijalankan di sistem operasi Windows',
          'option_d': 'Membutuhkan koneksi satelit untuk menghitungnya',
          'correct_option': 'A',
          'explanation':
              'MD5 dan SHA-1 telah terbukti secara kriptografis rentan terhadap collision attack sehingga wajib diganti SHA-256/SHA-3 atau bcrypt/Argon2.',
          'is_published': 1,
        },
        {
          'course_code': 'SBT-MTK-501',
          'question_type': 'Konsep',
          'difficulty': 'Menengah',
          'question_text':
              'Perbedaan utama antara Deterministic Finite Automata (DFA) dan Non-deterministic Finite Automata (NFA) adalah...',
          'code_block': '',
          'option_a': 'Pada DFA, setiap state memiliki tepat satu transisi untuk setiap simbol input dan tidak ada transisi epsilon (ε)',
          'option_b': 'NFA tidak memiliki state akhir (accept state)',
          'option_c': 'DFA tidak dapat mengenali bahasa reguler',
          'option_d': 'NFA memiliki memori pita tak terbatas seperti Mesin Turing',
          'correct_option': 'A',
          'explanation':
              'DFA bersifat deterministik (satu input mengarah ke tepat satu state berikutnya), sedangkan NFA mengizinkan banyak jalur atau transisi ε.',
          'is_published': 1,
        },
        {
          'course_code': 'SBT-SYS-501',
          'question_type': 'Studi Kasus',
          'difficulty': 'Dasar',
          'question_text':
              'Sebuah kampus menyewa layanan Google Workspace / Microsoft 365 siap pakai tanpa perlu mengelola server fisik maupun kode aplikasi. Model layanan cloud ini disebut...',
          'code_block': '',
          'option_a': 'IaaS (Infrastructure as a Service)',
          'option_b': 'PaaS (Platform as a Service)',
          'option_c': 'SaaS (Software as a Service)',
          'option_d': 'Bare Metal On-Premise',
          'correct_option': 'C',
          'explanation':
              'SaaS menyediakan perangkat lunak utuh siap digunakan oleh pengguna akhir melalui internet.',
          'is_published': 1,
        },
        // 53-59: Semester 6
        {
          'course_code': 'SBT-SEC-601',
          'question_type': 'Code Tracing',
          'difficulty': 'HOTS',
          'question_text':
              'Bagaimana cara paling efektif mencegah kerentanan SQL Injection pada kode backend saat menerima input email pengguna?',
          'code_block': r'''// Aman dengan Prepared Statement:
$stmt = $pdo->prepare("SELECT * FROM users WHERE email = ?");
$stmt->execute([$emailInput]);''',
          'option_a': 'Menggunakan Prepared Statements (Parameterized Queries)',
          'option_b': 'Menyembunyikan kolom input dengan CSS display:none',
          'option_c': 'Mengganti nama tabel database menjadi huruf kapital',
          'option_d': 'Membatasi panjang email maksimal 10 karakter',
          'correct_option': 'A',
          'explanation':
              'Prepared Statements memisahkan struktur perintah SQL dari data parameter sehingga karakter kutip dari pengguna tidak pernah dieksekusi sebagai perintah SQL.',
          'is_published': 1,
        },
        {
          'course_code': 'SBT-DSA-601',
          'question_type': 'Code Tracing',
          'difficulty': 'HOTS',
          'question_text':
              'Sebuah model deteksi spam menghasilkan True Positive (TP) = 80 dan False Positive (FP) = 20. Berapakah nilai Precision model tersebut?',
          'code_block': 'Precision = TP / (TP + FP)',
          'option_a': '0.60 (60%)',
          'option_b': '0.75 (75%)',
          'option_c': '0.80 (80%)',
          'option_d': '0.90 (90%)',
          'correct_option': 'C',
          'explanation':
              'Precision = 80 / (80 + 20) = 80 / 100 = 0.80 atau 80%.',
          'is_published': 1,
        },
        {
          'course_code': 'SBT-DSA-601',
          'question_type': 'Konsep',
          'difficulty': 'Menengah',
          'question_text':
              'Ketika model Machine Learning mencapai akurasi 99% pada data latih (training) namun anjlok menjadi 62% pada data uji (testing), kondisi ini disebut...',
          'code_block': '',
          'option_a': 'Underfitting',
          'option_b': 'Overfitting',
          'option_c': 'Data Normalization',
          'option_d': 'Feature Scaling',
          'correct_option': 'B',
          'explanation':
              'Overfitting terjadi ketika model terlalu menghafal pola dan noise data latih sehingga gagal melakukan generalisasi pada data baru.',
          'is_published': 1,
        },
        {
          'course_code': 'SBT-RPL-601',
          'question_type': 'Konsep',
          'difficulty': 'Dasar',
          'question_text':
              'Lima tahapan berurutan dalam kerangka kerja Design Thinking adalah...',
          'code_block': '',
          'option_a': 'Empathize -> Define -> Ideate -> Prototype -> Test',
          'option_b': 'Plan -> Code -> Build -> Deploy -> Monitor',
          'option_c': 'Input -> Process -> Output -> Storage -> Feedback',
          'option_d': 'Select -> From -> Where -> Group By -> Order By',
          'correct_option': 'A',
          'explanation':
              'Design Thinking dimulai dari empati pengguna (Empathize), merumuskan masalah (Define), menggali ide (Ideate), membuat purwarupa (Prototype), dan menguji (Test).',
          'is_published': 1,
        },
        {
          'course_code': 'SBT-SYS-601',
          'question_type': 'Konsep',
          'difficulty': 'Menengah',
          'question_text':
              'Protokol komunikasi ringan berbasis arsitektur Publish-Subscribe yang paling populer digunakan pada perangkat sensor IoT berdaya rendah adalah...',
          'code_block': '',
          'option_a': 'MQTT',
          'option_b': 'POP3',
          'option_c': 'Telnet',
          'option_d': 'SNMP',
          'correct_option': 'A',
          'explanation':
              'MQTT (Message Queuing Telemetry Transport) memiliki header sangat kecil dan hemat bandwidth untuk komunikasi sensor IoT.',
          'is_published': 1,
        },
        {
          'course_code': 'SBT-LIT-601',
          'question_type': 'Konsep',
          'difficulty': 'Dasar',
          'question_text':
              'Bagian pada proposal penelitian informatika yang menjelaskan batasan variabel, dataset, dan ruang lingkup pengujian agar penelitian tetap terukur adalah...',
          'code_block': '',
          'option_a': 'Batasan Masalah (Scope of Research)',
          'option_b': 'Daftar Riwayat Hidup',
          'option_c': 'Ucapan Terima Kasih',
          'option_d': 'Lampiran Kode Sumber',
          'correct_option': 'A',
          'explanation':
              'Batasan masalah memfokuskan ruang lingkup eksperimen agar tujuan penelitian dapat dicapai dan dievaluasi secara objektif.',
          'is_published': 1,
        },
        {
          'course_code': 'SBT-RPL-602',
          'question_type': 'Studi Kasus',
          'difficulty': 'Menengah',
          'question_text':
              'Dalam pengembangan Capstone Project berbasis tim, mengapa penggunaan Git branching (seperti feature branch dan pull request) sangat dianjurkan?',
          'code_block': '',
          'option_a': 'Mencegah kode fitur yang belum selesai merusak cabang utama (main) serta memfasilitasi code review',
          'option_b': 'Menggantikan kebutuhan akan basis data SQL',
          'option_c': 'Mempercepat kecepatan koneksi Wi-Fi kampus',
          'option_d': 'Menghapus riwayat commit anggota tim sebelumnya',
          'correct_option': 'A',
          'explanation':
              'Isolasi fitur pada branch terpisah menjaga stabilitas kode utama dan memungkinkan pemeriksaan kualitas sebelum digabungkan (merge).',
          'is_published': 1,
        },
      ];
}
