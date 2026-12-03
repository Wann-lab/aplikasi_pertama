class AppConstants {
  static const String appName = 'SobatTI';
  static const String appTagline =
      'Platform Pembelajaran, Rangkuman & Kuis Informatika';

  static const List<String> rumpunIlmuList = [
    'Semua Rumpun',
    'Pemrograman & Algoritma',
    'Matematika & Komputasi',
    'Sistem & Jaringan',
    'Rekayasa Perangkat Lunak',
    'Data Science & AI',
    'Keamanan Siber',
    'Literasi & Umum',
  ];

  static const List<String> difficultyLevels = [
    'Dasar',
    'Menengah',
    'HOTS',
  ];


  // Aturan Standar Kode Modul / Mata Kuliah SobatTI:
  // Format: SBT-<RUMPUN>-<SEMESTER><URUT> (Contoh: SBT-ALG-101, SBT-RPL-401)
  static const String courseCodeRuleFormat = 'SBT-<RUMPUN>-<SEM><URUT>';

  static const Map<String, String> rumpunCodePrefixes = {
    'Pemrograman & Algoritma': 'ALG',
    'Matematika & Komputasi': 'MTK',
    'Sistem & Jaringan': 'SYS',
    'Rekayasa Perangkat Lunak': 'RPL',
    'Data Science & AI': 'DSA',
    'Keamanan Siber': 'SEC',
    'Literasi & Umum': 'LIT',
  };

  static String buildCourseCode({
    required String rumpunIlmu,
    required int semester,
    required int sequence,
  }) {
    final prefix = rumpunCodePrefixes[rumpunIlmu] ?? 'GEN';
    final seqStr = sequence.toString().padLeft(2, '0');
    return 'SBT-$prefix-$semester$seqStr';
  }

  // SharedPreferences Keys
  static const String prefUserId = 'pref_user_id';
  static const String prefUserName = 'pref_user_name';
  static const String prefUserEmail = 'pref_user_email';
  static const String prefUserRole = 'pref_user_role'; // 'user' or 'admin'
  static const String prefIsDarkMode = 'pref_is_dark_mode';
  static const String prefIsEasyMode = 'pref_is_easy_mode';
  static const String prefDailyStreak = 'pref_daily_streak';
  static const String prefLastStudyDate = 'pref_last_study_date';
  static const String prefDailyTargetDone = 'pref_daily_target_done';
  static const String prefCompletedModules = 'pref_completed_modules';
  static const String prefUnlockedPackages = 'pref_unlocked_packages';
}
