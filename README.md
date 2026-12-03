# Paket 42 UI Micro-Interactions (Flutter)

Komponen UI interaktif lengkap (`01` sampai `42`) sesuai desain referensi, dibuat **100% menggunakan Flutter SDK bawaan (`material.dart`)** sehingga aman tanpa konflik dependency di `pubspec.yaml`.

## Cara Memasang di Aplikasi `media_pembelajaran_kuis`

1. Ekstrak file ZIP ini.
2. Salin folder `lib/widgets/micro_interactions_kit.dart` ke dalam folder `lib/widgets/` pada project Flutter kamu.
3. Untuk melihat semua 42 komponen dalam 1 halaman grid:
   ```dart
   import 'package:media_pembelajaran_kuis/widgets/micro_interactions_kit.dart';

   // Panggil di route atau tombol navigasi:
   Navigator.push(
     context,
     MaterialPageRoute(
       builder: (_) => const MicroInteractionsShowcasePage(),
     ),
   );
   ```
4. Untuk memakai komponen satuan di halaman kuis (misalnya progress bar soal, star rating skor, toggle suara/tema, atau tombol kirim jawaban):
   - `const Mi04ProgressBar(value: 0.7)` -> Progress pengerjaan soal
   - `const Mi30ProgressRing(progress: 0.85)` -> Lingkaran skor akhir kuis
   - `const Mi17StarRating()` -> Rating bintang hasil kuis
   - `const Mi13SendButton()` -> Tombol kirim jawaban
   - `const Mi41DayNight()` -> Mode terang / gelap
