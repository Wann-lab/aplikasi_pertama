/// Bank soal awal untuk latihan: 5 kelompok mata pelajaran x 10 soal = 50 pertanyaan.
class QuizQuestion {
  final String id;
  final String moduleId;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  const QuizQuestion({
    required this.id,
    required this.moduleId,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });
}

/// Bank soal awal untuk latihan: 5 kelompok mata pelajaran x 10 soal = 50 pertanyaan.
class QuestionBank {
  QuestionBank._();

  static List<QuizQuestion> byModule(String moduleId) {
    return all
        .where((QuizQuestion q) => q.moduleId == moduleId)
        .toList(); // growable, aman untuk di-shuffle
  }

  static const List<QuizQuestion> all = <QuizQuestion>[
    // ───────────── MODUL 1: DASAR PEMROGRAMAN ─────────────
    QuizQuestion(
      id: 'p01',
      moduleId: 'pemrograman',
      question:
          'Bahasa pemrograman apakah yang digunakan oleh framework Flutter?',
      options: <String>['Kotlin', 'Dart', 'Swift', 'JavaScript'],
      correctIndex: 1,
      explanation:
          'Flutter dibangun menggunakan Dart, bahasa yang dikembangkan oleh Google.',
    ),
    QuizQuestion(
      id: 'p02',
      moduleId: 'pemrograman',
      question:
          'Struktur data yang menyimpan pasangan key dan value pada Dart adalah ...',
      options: <String>['List', 'Set', 'Map', 'Queue'],
      correctIndex: 2,
      explanation: 'Map menyimpan data dalam bentuk pasangan key-value.',
    ),
    QuizQuestion(
      id: 'p03',
      moduleId: 'pemrograman',
      question:
          'Kata kunci untuk membuat konstanta pada waktu kompilasi di Dart adalah ...',
      options: <String>['final', 'static', 'const', 'var'],
      correctIndex: 2,
      explanation:
          'const menghasilkan nilai konstan yang sudah diketahui saat kompilasi.',
    ),
    QuizQuestion(
      id: 'p04',
      moduleId: 'pemrograman',
      question:
          'Perulangan yang memeriksa kondisi sebelum menjalankan blok kode adalah ...',
      options: <String>['while', 'do-while', 'switch', 'try-catch'],
      correctIndex: 0,
      explanation:
          'while mengevaluasi kondisi di awal, sedangkan do-while di akhir iterasi.',
    ),
    QuizQuestion(
      id: 'p05',
      moduleId: 'pemrograman',
      question:
          'Kompleksitas waktu algoritma pencarian biner (binary search) adalah ...',
      options: <String>['O(log n)', 'O(n)', 'O(n²)', 'O(1)'],
      correctIndex: 0,
      explanation:
          'Setiap langkah membuang separuh data, sehingga kompleksitasnya O(log n).',
    ),
    QuizQuestion(
      id: 'p06',
      moduleId: 'pemrograman',
      question:
          'Kemampuan sebuah kelas untuk memakai properti kelas lain disebut ...',
      options: <String>[
        'Enkapsulasi',
        'Polimorfisme',
        'Pewarisan (inheritance)',
        'Overloading'
      ],
      correctIndex: 2,
      explanation:
          'Pewarisan memungkinkan kelas turunan memakai ulang anggota kelas induk.',
    ),
    QuizQuestion(
      id: 'p07',
      moduleId: 'pemrograman',
      question:
          'Tipe data yang tepat untuk menyimpan bilangan desimal di Dart adalah ...',
      options: <String>['int', 'double', 'bool', 'String'],
      correctIndex: 1,
      explanation: 'double dipakai untuk bilangan pecahan, contohnya 3.14.',
    ),
    QuizQuestion(
      id: 'p08',
      moduleId: 'pemrograman',
      question:
          'Struktur data dengan prinsip LIFO (Last In First Out) adalah ...',
      options: <String>['Queue', 'Array', 'Stack', 'Graph'],
      correctIndex: 2,
      explanation:
          'Pada Stack, elemen yang terakhir masuk akan keluar lebih dahulu.',
    ),
    QuizQuestion(
      id: 'p09',
      moduleId: 'pemrograman',
      question:
          'Kata kunci untuk fungsi yang tidak mengembalikan nilai di Dart adalah ...',
      options: <String>['null', 'empty', 'none', 'void'],
      correctIndex: 3,
      explanation:
          'Tipe kembalian void menandakan fungsi tidak mengembalikan nilai apa pun.',
    ),
    QuizQuestion(
      id: 'p10',
      moduleId: 'pemrograman',
      question:
          'Widget Flutter yang dipakai untuk tampilan yang state-nya dapat berubah adalah ...',
      options: <String>[
        'StatelessWidget',
        'ChangeNotifier',
        'StatefulWidget',
        'InheritedModel'
      ],
      correctIndex: 2,
      explanation:
          'StatefulWidget memiliki State yang dapat berubah dan memicu rebuild tampilan.',
    ),

    // ───────────── MODUL 2: JARINGAN KOMPUTER ─────────────
    QuizQuestion(
      id: 'n01',
      moduleId: 'jaringan',
      question: 'Kepanjangan dari IP pada istilah alamat IP adalah ...',
      options: <String>[
        'Internet Protocol',
        'Internal Process',
        'Integrated Port',
        'Information Packet'
      ],
      correctIndex: 0,
      explanation: 'IP adalah singkatan dari Internet Protocol.',
    ),
    QuizQuestion(
      id: 'n02',
      moduleId: 'jaringan',
      question: 'Port default untuk protokol HTTPS adalah ...',
      options: <String>['80', '21', '443', '25'],
      correctIndex: 2,
      explanation:
          'HTTPS menggunakan port 443, sedangkan HTTP biasa memakai port 80.',
    ),
    QuizQuestion(
      id: 'n03',
      moduleId: 'jaringan',
      question:
          'Protokol yang menerjemahkan nama domain menjadi alamat IP adalah ...',
      options: <String>['DHCP', 'DNS', 'FTP', 'SNMP'],
      correctIndex: 1,
      explanation:
          'DNS (Domain Name System) memetakan nama domain ke alamat IP.',
    ),
    QuizQuestion(
      id: 'n04',
      moduleId: 'jaringan',
      question: 'Pada model OSI, lapisan Network berada pada layer ke-...',
      options: <String>['2', '4', '5', '3'],
      correctIndex: 3,
      explanation:
          'Urutan OSI: Physical(1), Data Link(2), Network(3), Transport(4), dst.',
    ),
    QuizQuestion(
      id: 'n05',
      moduleId: 'jaringan',
      question: 'Alamat IPv4 memiliki panjang ... bit.',
      options: <String>['32', '64', '128', '16'],
      correctIndex: 0,
      explanation: 'IPv4 berukuran 32 bit, sedangkan IPv6 berukuran 128 bit.',
    ),
    QuizQuestion(
      id: 'n06',
      moduleId: 'jaringan',
      question:
          'Perangkat yang menghubungkan dua jaringan berbeda dan menentukan jalur paket adalah ...',
      options: <String>['Hub', 'Switch', 'Router', 'Repeater'],
      correctIndex: 2,
      explanation:
          'Router meneruskan paket antar jaringan berdasarkan alamat IP tujuan.',
    ),
    QuizQuestion(
      id: 'n07',
      moduleId: 'jaringan',
      question: 'Protokol yang digunakan untuk mengirim email adalah ...',
      options: <String>['POP3', 'IMAP', 'HTTP', 'SMTP'],
      correctIndex: 3,
      explanation:
          'SMTP (Simple Mail Transfer Protocol) mengirim email; POP3 dan IMAP untuk menerima.',
    ),
    QuizQuestion(
      id: 'n08',
      moduleId: 'jaringan',
      question:
          'Topologi jaringan yang menghubungkan semua perangkat ke satu titik pusat adalah topologi ...',
      options: <String>['Bus', 'Star', 'Ring', 'Mesh'],
      correctIndex: 1,
      explanation:
          'Pada topologi star, seluruh node terhubung ke switch atau hub pusat.',
    ),
    QuizQuestion(
      id: 'n09',
      moduleId: 'jaringan',
      question: 'Port default untuk protokol HTTP adalah ...',
      options: <String>['80', '443', '22', '53'],
      correctIndex: 0,
      explanation: 'HTTP memakai port 80; port 22 untuk SSH dan 53 untuk DNS.',
    ),
    QuizQuestion(
      id: 'n10',
      moduleId: 'jaringan',
      question:
          'Protokol transport yang bersifat connection-oriented dan andal adalah ...',
      options: <String>['UDP', 'ICMP', 'TCP', 'ARP'],
      correctIndex: 2,
      explanation:
          'TCP membangun koneksi dan menjamin data terkirim secara berurutan.',
    ),

    // ───────────── MODUL 3: MATEMATIKA DASAR ─────────────
    QuizQuestion(
      id: 'm01',
      moduleId: 'matematika',
      question: 'Hasil dari 15 × 12 adalah ...',
      options: <String>['170', '180', '190', '160'],
      correctIndex: 1,
      explanation: '15 × 12 = 15 × 10 + 15 × 2 = 150 + 30 = 180.',
    ),
    QuizQuestion(
      id: 'm02',
      moduleId: 'matematika',
      question: 'Akar kuadrat dari 144 adalah ...',
      options: <String>['14', '11', '13', '12'],
      correctIndex: 3,
      explanation: '12 × 12 = 144, sehingga √144 = 12.',
    ),
    QuizQuestion(
      id: 'm03',
      moduleId: 'matematika',
      question:
          'Keliling lingkaran dengan jari-jari 7 cm (π = 22/7) adalah ...',
      options: <String>['44 cm', '154 cm', '22 cm', '49 cm'],
      correctIndex: 0,
      explanation: 'K = 2 × π × r = 2 × 22/7 × 7 = 44 cm.',
    ),
    QuizQuestion(
      id: 'm04',
      moduleId: 'matematika',
      question: 'Nilai dari 2 pangkat 10 (2¹⁰) adalah ...',
      options: <String>['512', '1.024', '2.048', '1.000'],
      correctIndex: 1,
      explanation: '2¹⁰ = 1.024.',
    ),
    QuizQuestion(
      id: 'm05',
      moduleId: 'matematika',
      question: 'Turunan dari f(x) = x² adalah ...',
      options: <String>['x', 'x³', '2x', '2'],
      correctIndex: 2,
      explanation:
          'Dengan aturan pangkat, d/dx (xⁿ) = n·xⁿ⁻¹ sehingga hasilnya 2x.',
    ),
    QuizQuestion(
      id: 'm06',
      moduleId: 'matematika',
      question: 'Jumlah seluruh sudut dalam sebuah segitiga adalah ...',
      options: <String>['90°', '270°', '360°', '180°'],
      correctIndex: 3,
      explanation: 'Jumlah sudut dalam segitiga selalu 180°.',
    ),
    QuizQuestion(
      id: 'm07',
      moduleId: 'matematika',
      question: 'Bilangan prima terkecil adalah ...',
      options: <String>['2', '1', '3', '0'],
      correctIndex: 0,
      explanation:
          '2 adalah bilangan prima terkecil dan satu-satunya prima yang genap.',
    ),
    QuizQuestion(
      id: 'm08',
      moduleId: 'matematika',
      question: '25% dari 240 adalah ...',
      options: <String>['50', '60', '70', '80'],
      correctIndex: 1,
      explanation: '25% = 1/4, sehingga 240 ÷ 4 = 60.',
    ),
    QuizQuestion(
      id: 'm09',
      moduleId: 'matematika',
      question: 'Nilai pendekatan bilangan π (pi) adalah ...',
      options: <String>['2,71', '3,14', '1,62', '4,13'],
      correctIndex: 1,
      explanation:
          'π ≈ 3,14159...; sedangkan 2,71 adalah pendekatan bilangan e.',
    ),
    QuizQuestion(
      id: 'm10',
      moduleId: 'matematika',
      question: 'Luas persegi dengan panjang sisi 9 cm adalah ...',
      options: <String>['36 cm²', '18 cm²', '81 cm²', '72 cm²'],
      correctIndex: 2,
      explanation: 'Luas = sisi × sisi = 9 × 9 = 81 cm².',
    ),

    // ───────────── MODUL 4: SAINS UMUM ─────────────
    QuizQuestion(
      id: 's01',
      moduleId: 'sains',
      question: 'Rumus kimia dari air adalah ...',
      options: <String>['CO₂', 'H₂O', 'O₂', 'NaCl'],
      correctIndex: 1,
      explanation:
          'Satu molekul air terdiri dari 2 atom hidrogen dan 1 atom oksigen.',
    ),
    QuizQuestion(
      id: 's02',
      moduleId: 'sains',
      question: 'Planet yang paling dekat dengan Matahari adalah ...',
      options: <String>['Venus', 'Bumi', 'Mars', 'Merkurius'],
      correctIndex: 3,
      explanation: 'Merkurius adalah planet pertama dari Matahari.',
    ),
    QuizQuestion(
      id: 's03',
      moduleId: 'sains',
      question: 'Gas yang paling banyak terkandung di atmosfer Bumi adalah ...',
      options: <String>['Oksigen', 'Karbon dioksida', 'Nitrogen', 'Argon'],
      correctIndex: 2,
      explanation:
          'Nitrogen menyusun sekitar 78% atmosfer, sedangkan oksigen sekitar 21%.',
    ),
    QuizQuestion(
      id: 's04',
      moduleId: 'sains',
      question: 'Satuan gaya dalam Sistem Internasional (SI) adalah ...',
      options: <String>['Joule', 'Newton', 'Watt', 'Pascal'],
      correctIndex: 1,
      explanation:
          'Satuan gaya adalah Newton (N); Joule untuk energi, Watt untuk daya.',
    ),
    QuizQuestion(
      id: 's05',
      moduleId: 'sains',
      question:
          'Proses tumbuhan hijau membuat makanan dengan bantuan cahaya matahari disebut ...',
      options: <String>[
        'Respirasi',
        'Fermentasi',
        'Fotosintesis',
        'Transpirasi'
      ],
      correctIndex: 2,
      explanation:
          'Fotosintesis mengubah CO₂ dan air menjadi glukosa dan oksigen.',
    ),
    QuizQuestion(
      id: 's06',
      moduleId: 'sains',
      question:
          'Organ tubuh manusia yang memompa darah ke seluruh tubuh adalah ...',
      options: <String>['Paru-paru', 'Hati', 'Ginjal', 'Jantung'],
      correctIndex: 3,
      explanation:
          'Jantung adalah pompa otot yang mengalirkan darah melalui pembuluh darah.',
    ),
    QuizQuestion(
      id: 's07',
      moduleId: 'sains',
      question: 'Kecepatan cahaya di ruang hampa kira-kira ...',
      options: <String>[
        '300.000 km/detik',
        '150.000 km/detik',
        '30.000 km/detik',
        '3.000.000 km/detik'
      ],
      correctIndex: 0,
      explanation:
          'Kecepatan cahaya sekitar 299.792 km/detik, dibulatkan menjadi 300.000 km/detik.',
    ),
    QuizQuestion(
      id: 's08',
      moduleId: 'sains',
      question: 'Simbol unsur kimia untuk emas adalah ...',
      options: <String>['Ag', 'Au', 'Fe', 'Gd'],
      correctIndex: 1,
      explanation: 'Au berasal dari bahasa Latin "aurum"; Ag adalah perak.',
    ),
    QuizQuestion(
      id: 's09',
      moduleId: 'sains',
      question: 'Planet yang dijuluki Planet Merah adalah ...',
      options: <String>['Jupiter', 'Saturnus', 'Mars', 'Venus'],
      correctIndex: 2,
      explanation:
          'Permukaan Mars kaya besi oksida (karat) sehingga tampak kemerahan.',
    ),
    QuizQuestion(
      id: 's10',
      moduleId: 'sains',
      question: 'Hukum Newton I juga dikenal sebagai hukum ...',
      options: <String>[
        'Aksi-reaksi',
        'Gravitasi',
        'Percepatan',
        'Kelembaman (inersia)'
      ],
      correctIndex: 3,
      explanation:
          'Benda cenderung mempertahankan keadaan diam atau geraknya jika tidak ada gaya luar.',
    ),

    // ───────────── MODUL 5: BAHASA & PENGETAHUAN UMUM ─────────────
    QuizQuestion(
      id: 'b01',
      moduleId: 'bahasa_umum',
      question: 'Gagasan utama dalam sebuah paragraf adalah ...',
      options: <String>[
        'Kalimat penutup saja',
        'Inti pembahasan paragraf',
        'Daftar pustaka',
        'Contoh tambahan yang tidak terkait'
      ],
      correctIndex: 1,
      explanation:
          'Gagasan utama menyatakan inti pembahasan yang dikembangkan dalam paragraf.',
    ),
    QuizQuestion(
      id: 'b02',
      moduleId: 'bahasa_umum',
      question: 'Kata yang memiliki makna mirip dengan kata lain disebut ...',
      options: <String>['Antonim', 'Homonim', 'Sinonim', 'Akronim'],
      correctIndex: 2,
      explanation:
          'Sinonim adalah kata yang mempunyai makna sama atau hampir sama.',
    ),
    QuizQuestion(
      id: 'b03',
      moduleId: 'bahasa_umum',
      question: 'Kalimat yang efektif sebaiknya ...',
      options: <String>[
        'Bertele-tele',
        'Mengandung pengulangan yang tidak perlu',
        'Tidak memiliki subjek',
        'Jelas, hemat, dan sesuai kaidah'
      ],
      correctIndex: 3,
      explanation:
          'Kalimat efektif menyampaikan pesan dengan jelas, hemat, dan mengikuti kaidah bahasa.',
    ),
    QuizQuestion(
      id: 'b04',
      moduleId: 'bahasa_umum',
      question: 'Antonim dari kata “optimis” adalah ...',
      options: <String>['Pesimis', 'Realistis', 'Aktif', 'Kreatif'],
      correctIndex: 0,
      explanation:
          'Optimis berarti memiliki harapan baik, sedangkan pesimis cenderung mengharapkan hasil buruk.',
    ),
    QuizQuestion(
      id: 'b05',
      moduleId: 'bahasa_umum',
      question:
          'Tanda baca yang lazim digunakan pada akhir kalimat tanya adalah ...',
      options: <String>[
        'Titik (.)',
        'Koma (,)',
        'Tanda tanya (?)',
        'Titik dua (:)'
      ],
      correctIndex: 2,
      explanation: 'Kalimat tanya langsung diakhiri dengan tanda tanya.',
    ),
    QuizQuestion(
      id: 'b06',
      moduleId: 'bahasa_umum',
      question: 'Proklamasi kemerdekaan Indonesia dibacakan pada tanggal ...',
      options: <String>[
        '1 Juni 1945',
        '17 Agustus 1945',
        '10 November 1945',
        '20 Mei 1908'
      ],
      correctIndex: 1,
      explanation:
          'Proklamasi kemerdekaan Republik Indonesia dibacakan pada 17 Agustus 1945.',
    ),
    QuizQuestion(
      id: 'b07',
      moduleId: 'bahasa_umum',
      question: 'Semboyan negara Indonesia adalah ...',
      options: <String>[
        'Tut Wuri Handayani',
        'Ing Ngarsa Sung Tuladha',
        'Jalesveva Jayamahe',
        'Bhinneka Tunggal Ika'
      ],
      correctIndex: 3,
      explanation:
          'Bhinneka Tunggal Ika berarti berbeda-beda tetapi tetap satu.',
    ),
    QuizQuestion(
      id: 'b08',
      moduleId: 'bahasa_umum',
      question:
          'Proses memeriksa data, metode, dan bukti agar klaim ilmiah dapat dipertanggungjawabkan disebut ...',
      options: <String>[
        'Proses verifikasi ilmiah',
        'Iklan komersial',
        'Komentar anonim',
        'Judul sensasional'
      ],
      correctIndex: 0,
      explanation:
          'Verifikasi ilmiah memeriksa data, metode, dan bukti agar klaim dapat dipertanggungjawabkan.',
    ),
    QuizQuestion(
      id: 'b09',
      moduleId: 'bahasa_umum',
      question:
          'Sumber informasi daring yang lebih layak dijadikan rujukan akademik adalah ...',
      options: <String>[
        'Pesan berantai tanpa sumber',
        'Unggahan anonim',
        'Artikel ilmiah dengan penulis dan penerbit jelas',
        'Komentar tanpa bukti'
      ],
      correctIndex: 2,
      explanation:
          'Sumber akademik dengan identitas penulis, penerbit, metode, dan referensi lebih mudah diverifikasi.',
    ),
    QuizQuestion(
      id: 'b10',
      moduleId: 'bahasa_umum',
      question:
          'Ketika menerima berita yang meragukan, tindakan terbaik adalah ...',
      options: <String>[
        'Langsung meneruskan',
        'Memeriksa sumber pembanding tepercaya',
        'Mengubah judul agar menarik',
        'Menghapus nama sumber'
      ],
      correctIndex: 1,
      explanation:
          'Membandingkan dengan sumber tepercaya membantu mengurangi penyebaran informasi keliru.',
    ),
  ];
}
