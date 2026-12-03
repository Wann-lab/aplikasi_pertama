import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/curriculum_provider.dart';
import '../../providers/theme_provider.dart';
import 'course_mading_screen.dart';
import 'profile_detail_screen.dart';

class AccountTab extends StatelessWidget {
  final void Function(int tabIndex)? onSelectTab;

  const AccountTab({super.key, this.onSelectTab});

  Future<void> _pickAvatarImage(BuildContext context, ImageSource source) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: source,
        maxWidth: 720,
        maxHeight: 720,
        imageQuality: 88,
      );
      if (picked != null && context.mounted) {
        await context.read<AuthProvider>().updateAvatarPath(picked.path);
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Foto profil berhasil diperbarui!'),
          ),
        );
      }
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Kamera/Galeri tidak tersedia pada perangkat ini. Coba sumber lain.'),
        ),
      );
    }
  }

  void _openAvatarSourceSheet(BuildContext context) {
    final hasAvatar = context.read<AuthProvider>().avatarPath.isNotEmpty;
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Ubah Foto Profil',
              style:
                  AppTheme.jakarta(fontSize: 18, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 6),
            Text(
              'Pilih sumber gambar untuk foto profil & sertifikat Anda.',
              style:
                  AppTheme.jakarta(fontSize: 12.5, color: AppColors.slateMuted),
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.midnightNavy,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.camera_alt_rounded,
                    color: AppColors.champagneGold),
              ),
              title: Text(
                'Ambil Foto dari Kamera',
                style: AppTheme.jakarta(
                    fontSize: 14.5, fontWeight: FontWeight.w800),
              ),
              subtitle: const Text('Gunakan kamera perangkat secara langsung'),
              onTap: () {
                Navigator.pop(ctx);
                _pickAvatarImage(context, ImageSource.camera);
              },
            ),
            const Divider(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.softGold,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.champagneGold),
                ),
                child: const Icon(Icons.photo_library_rounded,
                    color: AppColors.midnightNavy),
              ),
              title: Text(
                'Pilih dari Galeri',
                style: AppTheme.jakarta(
                    fontSize: 14.5, fontWeight: FontWeight.w800),
              ),
              subtitle: const Text('Ambil foto yang tersimpan di galeri'),
              onTap: () {
                Navigator.pop(ctx);
                _pickAvatarImage(context, ImageSource.gallery);
              },
            ),
            if (hasAvatar) ...[
              const Divider(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.crimsonFail.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.delete_outline_rounded,
                      color: AppColors.crimsonFail),
                ),
                title: Text(
                  'Hapus Foto Profil',
                  style: AppTheme.jakarta(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.crimsonFail,
                  ),
                ),
                onTap: () async {
                  Navigator.pop(ctx);
                  await context.read<AuthProvider>().clearAvatar();
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _openSavedMaterialsSheet(BuildContext context) {
    final auth = context.read<AuthProvider>();
    final curr = context.read<CurriculumProvider>();
    final savedCourses = curr.allCourses
        .where((c) => auth.completedModules.contains(c.courseCode))
        .toList();

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Modul Terselesaikan (${savedCourses.length})',
              style:
                  AppTheme.jakarta(fontSize: 18, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 6),
            Text(
              'Daftar mata kuliah yang sudah Anda tuntaskan.',
              style:
                  AppTheme.jakarta(fontSize: 12.5, color: AppColors.slateMuted),
            ),
            const SizedBox(height: 12),
            if (savedCourses.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 18),
                child: Text(
                  'Belum ada modul terselesaikan. Buka tab Mading dan selesaikan pembelajaran 16 pertemuan.',
                  style: AppTheme.jakarta(fontSize: 13),
                ),
              )
            else
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: savedCourses.length,
                  separatorBuilder: (_, __) => const Divider(height: 12),
                  itemBuilder: (_, idx) {
                    final course = savedCourses[idx];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: AppColors.midnightNavy,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.verified_rounded,
                          size: 20,
                          color: AppColors.champagneGold,
                        ),
                      ),
                      title: Text(
                        course.courseName,
                        style: AppTheme.jakarta(
                            fontSize: 13.5, fontWeight: FontWeight.w800),
                      ),
                      subtitle: Text(course.rumpunIlmu),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        Navigator.pop(ctx);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CourseMadingScreen(course: course),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showInfoDialog(BuildContext context, String title, String body) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title,
            style: AppTheme.jakarta(fontSize: 17, fontWeight: FontWeight.w900)),
        content: Text(body, style: AppTheme.jakarta(fontSize: 13.5, height: 1.45)),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final themeProv = context.watch<ThemeProvider>();
    final isEasy = themeProv.isEasyMode;
    final isDark = themeProv.isDarkMode;
    final user = auth.currentUser;

    final displayName = user?.name ?? 'Mahasiswa SobatTI';
    final displayEmail = user?.email ?? 'mahasiswa@ranah.id';
    final statusText = user?.studentLevel ?? 'Peserta Program Informatika';
    final initial =
        displayName.isNotEmpty ? displayName[0].toUpperCase() : 'R';
    final avatarFile =
        auth.avatarPath.isNotEmpty ? File(auth.avatarPath) : null;
    final hasValidAvatar = avatarFile != null && avatarFile.existsSync();

    final menuItems = [
      _SettingRowData(
        icon: Icons.folder_rounded,
        label: 'Modul Terselesaikan',
        onTap: () => _openSavedMaterialsSheet(context),
      ),
      _SettingRowData(
        icon: Icons.workspace_premium_rounded,
        label: 'Sertifikasi & Rapor PDF',
        onTap: () => onSelectTab?.call(2),
      ),
      _SettingRowData(
        icon: Icons.tune_rounded,
        label: 'Pengaturan Evaluasi & Ujian',
        onTap: () => _showInfoDialog(
          context,
          'Sistem Evaluasi 16 Pertemuan',
          '• Latihan Mingguan (Pertemuan 1–7 & 9–15): 10 soal acak terkurasi dengan pembahasan instan.\n'
              '• Mid-Track Competency Assessment (Pertemuan 8): Ujian evaluasi tengah program 50 soal.\n'
              '• Capstone Mastery Examination (Pertemuan 16): Ujian komprehensif 50 soal untuk syarat kelulusan & sertifikasi PDF.',
        ),
      ),
      _SettingRowData(
        icon: Icons.help_rounded,
        label: 'Bantuan',
        onTap: () => _showInfoDialog(
          context,
          'Pusat Bantuan SobatTI',
          '1. Jelajahi 7 jalur keahlian utama di tab Home atau Mading.\n'
              '2. Selesaikan seluruh mata kuliah dalam satu jalur besar (misalnya Pemrograman & Algoritma) untuk membuka Sertifikat Kelulusan PDF profesional.\n'
              '3. Ketuk foto profil untuk mengunggah gambar melalui Kamera maupun Galeri.',
        ),
      ),
      _SettingRowData(
        icon: Icons.chat_bubble_rounded,
        label: 'Hubungi Pengelola',
        onTap: () => _showInfoDialog(
          context,
          'Hubungi Pengelola Platform',
          'Email Pengelola: admin@sobatti.id\n'
              'Layanan Dukungan: SobatTI Global Academy\n'
              'Jam Operasional: Senin – Jumat, 08.00 – 17.00 WIB',
        ),
      ),
      _SettingRowData(
        icon: Icons.info_rounded,
        label: 'Tentang Kami',
        onTap: () => _showInfoDialog(
          context,
          'Tentang SobatTI',
          'SobatTI adalah platform pembelajaran teknologi & rekayasa komputasi berstandar global dengan struktur 16 pertemuan per mata kuliah, evaluasi 50 soal, dan sertifikasi digital terverifikasi.',
        ),
      ),
      _SettingRowData(
        icon: Icons.description_rounded,
        label: 'Kebijakan Privasi',
        onTap: () => _showInfoDialog(
          context,
          'Kebijakan Privasi',
          'Seluruh data profil, foto, progres belajar 16 pertemuan, dan riwayat skor ujian disimpan secara aman di perangkat Anda.',
        ),
      ),
      _SettingRowData(
        icon: Icons.article_rounded,
        label: 'Syarat dan Ketentuan',
        onTap: () => _showInfoDialog(
          context,
          'Syarat dan Ketentuan',
          'Sertifikat PDF diterbitkan secara resmi bagi peserta yang menuntaskan seluruh mata kuliah pada jalur keahlian pilihan.',
        ),
      ),
    ];

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 108),
        children: [
          Text(
            'Profil & Pengaturan',
            style: AppTheme.jakarta(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: isDark ? Colors.white : AppColors.midnightNavy,
            ),
          ),
          const SizedBox(height: 14),

          // 1. Top Navy + Gold Profile Card with Photo Upload + Symbol-Only Mode Toggles
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.midnightNavy,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: AppColors.champagneGold,
                width: 1.8,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.16),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    GestureDetector(
                      onTap: () => _openAvatarSourceSheet(context),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: 70,
                            height: 70,
                            decoration: BoxDecoration(
                              color: AppColors.champagneGold,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white,
                                width: 2,
                              ),
                              image: hasValidAvatar
                                  ? DecorationImage(
                                      image: FileImage(avatarFile),
                                      fit: BoxFit.cover,
                                    )
                                  : null,
                            ),
                            alignment: Alignment.center,
                            child: hasValidAvatar
                                ? null
                                : Text(
                                    initial,
                                    style: AppTheme.jakarta(
                                      fontSize: 28,
                                      fontWeight: FontWeight.w900,
                                      color: AppColors.midnightNavy,
                                    ),
                                  ),
                          ),
                          Positioned(
                            right: -2,
                            bottom: -2,
                            child: Container(
                              width: 26,
                              height: 26,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.midnightNavy,
                                  width: 1.4,
                                ),
                              ),
                              child: const Icon(
                                Icons.camera_alt_rounded,
                                size: 14,
                                color: AppColors.midnightNavy,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.jakarta(
                              fontSize: 19,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            displayEmail,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.jakarta(
                              fontSize: 13,
                              color: Colors.white70,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 3.5),
                            decoration: BoxDecoration(
                              color: AppColors.champagneGold
                                  .withValues(alpha: 0.22),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              statusText,
                              style: AppTheme.jakarta(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.champagneGold,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const ProfileDetailScreen(),
                                ),
                              );
                            },
                            borderRadius: BorderRadius.circular(18),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 18, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.06),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: AppColors.champagneGold,
                                  width: 1.3,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Detail Profil',
                                    style: AppTheme.jakarta(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.champagneGold,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(
                                    Icons.edit_rounded,
                                    size: 13,
                                    color: AppColors.champagneGold,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Divider(
                  color: AppColors.champagneGold.withValues(alpha: 0.45),
                  height: 1,
                ),
                const SizedBox(height: 14),

                // Two Symbol-Only Interactive Icon Buttons: Mode Ramah Mata & Tema Gelap/Terang
                Row(
                  children: [
                    Expanded(
                      child: _symbolOnlyToggleButton(
                        active: isEasy,
                        tooltip: isEasy
                            ? 'Mode Ramah Mata: Aktif'
                            : 'Mode Ramah Mata',
                        icon: Icons.visibility_rounded,
                        onTap: () => themeProv.toggleEasyMode(!isEasy),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _symbolOnlyToggleButton(
                        active: isDark,
                        tooltip: isDark ? 'Tema Gelap: Aktif' : 'Tema Gelap',
                        icon: isDark
                            ? Icons.wb_sunny_rounded
                            : Icons.nightlight_round,
                        onTap: () => themeProv.toggleDarkMode(!isDark),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // 2. Structured Settings Menu Container
          Container(
            decoration: BoxDecoration(
              color: AppColors.midnightNavy,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: AppColors.champagneGold,
                width: 1.6,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 12,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              children: List.generate(menuItems.length, (idx) {
                final item = menuItems[idx];
                final isLast = idx == menuItems.length - 1;
                return Column(
                  children: [
                    InkWell(
                      onTap: item.onTap,
                      borderRadius: BorderRadius.vertical(
                        top: idx == 0 ? const Radius.circular(22) : Radius.zero,
                        bottom: isLast ? const Radius.circular(22) : Radius.zero,
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: isEasy ? 15 : 13,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 28,
                              height: 28,
                              decoration: const BoxDecoration(
                                color: AppColors.champagneGold,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                item.icon,
                                size: 16,
                                color: AppColors.midnightNavy,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                item.label,
                                style: AppTheme.jakarta(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right_rounded,
                              size: 22,
                              color: AppColors.champagneGold,
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (!isLast)
                      Divider(
                        height: 1,
                        indent: 16,
                        endIndent: 16,
                        color: AppColors.champagneGold.withValues(alpha: 0.25),
                      ),
                  ],
                );
              }),
            ),
          ),
          const SizedBox(height: 18),

          // 3. Full-Width Red "Keluar dari Akun" Button
          SizedBox(
            height: isEasy ? 56 : 52,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.crimsonFail,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                  side: const BorderSide(
                    color: AppColors.crimsonFail,
                    width: 1.2,
                  ),
                ),
              ),
              onPressed: () async {
                await context.read<AuthProvider>().logout();
                if (!context.mounted) return;
                Navigator.pushNamedAndRemoveUntil(
                    context, '/login', (route) => false);
              },
              icon: const Icon(Icons.logout_rounded, size: 22),
              label: Text(
                'Keluar dari Akun',
                style: AppTheme.jakarta(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _symbolOnlyToggleButton({
    required bool active,
    required String tooltip,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: active ? AppColors.softGold : const Color(0xFF15284B),
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            height: 54,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: AppColors.champagneGold,
                width: active ? 2.0 : 1.4,
              ),
            ),
            alignment: Alignment.center,
            child: Icon(
              icon,
              size: 26,
              color:
                  active ? AppColors.midnightNavy : AppColors.champagneGold,
            ),
          ),
        ),
      ),
    );
  }
}

class _SettingRowData {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _SettingRowData({
    required this.icon,
    required this.label,
    required this.onTap,
  });
}
