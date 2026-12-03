# Paket Lengkap Modul Kuis Mata Kuliah (Flutter)

Paket ZIP ini berisi implementasi lengkap dan bebas warning (`flutter analyze` clean) untuk fitur kuis per mata kuliah beserta panduan memperbaiki 4 warning lint pada file lain di proyekmu.

## Struktur File di Dalam ZIP
- `lib/models/quiz_models.dart` — Model `CourseQuizRule`, `QuizQuestion`, `QuizOption`, `CourseQuizSession`, dan enum `QuestionDifficulty` (`dasar`, `menengah`, `hots`).
- `lib/screens/quiz/course_quiz_lobby_screen.dart` — Halaman lobby aturan kuis mata kuliah (dilengkapi proteksi error loading, validasi tombol jika soal kosong / kuota harian habis, dan info mode terkunci).
- `lib/screens/quiz/course_quiz_play_screen.dart` — Halaman pengerjaan kuis lengkap dengan countdown timer, mode `practice` (pembahasan langsung) & `exam` (simulasi ujian), perhitungan skor berbobot skala 100, serta layar hasil & pembahasan.
- `lib/services/database_helper_quiz_methods.dart` — Mixin `CourseQuizDatabaseMixin` berisi seluruh 6 method database (`getCourseQuizRule`, `getCourseMasteryStats`, `getTodayAttemptCount`, `resetCourseQuestionHistory`, `startCourseQuizSession`, `submitCourseQuizResult`) dan pembuatan tabel SQLite otomatis (`CREATE TABLE IF NOT EXISTS`).
- `lib/services/database_helper.dart` — Contoh `DatabaseHelper` lengkap yang sudah memasang `with CourseQuizDatabaseMixin`.

---

## Cara Integrasi Tanpa Menghapus Tabel Database Lama

Jika di proyekmu sudah ada `lib/services/database_helper.dart` (misalnya untuk tabel semester, mata kuliah, paket belajar, voucher, atau sertifikat):

1. Salin `lib/models/quiz_models.dart`, `lib/services/database_helper_quiz_methods.dart`, `lib/screens/quiz/course_quiz_lobby_screen.dart`, dan `lib/screens/quiz/course_quiz_play_screen.dart` ke folder proyekmu.
2. Buka `lib/services/database_helper.dart` milikmu, lalu tambahkan mixin:
   ```dart
   import 'database_helper_quiz_methods.dart';

   class DatabaseHelper with CourseQuizDatabaseMixin {
     // ... kode DatabaseHelper milikmu tetap utuh ...
   }
   ```
3. Panggil `await ensureQuizTables(db);` di dalam `onCreate` dan `onOpen` pada `openDatabase(...)` agar tabel kuis langsung terbuat aman tanpa mengubah versi database.

---

## Cara Memperbaiki 4 Warning Lint Lainnya (`flutter analyze`)

### 1. `lib/screens/admin/admin_dashboard_screen.dart` (Baris 587, 630, 738)
Warning `use_build_context_synchronously` muncul karena `BuildContext` lokal (seperti `dialogContext` di `showDialog`) dipakai setelah `await`, sementara pengecekan `if (!mounted) return;` mengecek `State`, bukan `dialogContext`.

Perbaiki ketiga baris tersebut dengan mengecek `.mounted` pada `BuildContext` lokalnya:
```dart
await prosesAsync();
if (!dialogContext.mounted) return;
Navigator.pop(dialogContext);
```
*(Jika yang dipakai setelah `await` adalah `context` milik `State`, pastikan `if (!mounted) return;` ditulis tepat sebelum baris yang memakai `context`.)*

### 2. `lib/services/certificate_service.dart` (Baris 556, kolom 44)
Tambahkan kata kunci `const` tepat sebelum pemanggilan constructor pada baris 556 kolom 44 (misalnya `const TextStyle(...)` atau `const SizedBox(...)`).
