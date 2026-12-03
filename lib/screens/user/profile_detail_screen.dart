import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../providers/auth_provider.dart';

class ProfileDetailScreen extends StatelessWidget {
  const ProfileDetailScreen({super.key});

  Future<void> _pickAvatar(BuildContext context, ImageSource source) async {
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
            content: Text('Foto profil berhasil diunggah!'),
          ),
        );
      }
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tidak dapat mengakses kamera/galeri pada perangkat ini.'),
        ),
      );
    }
  }

  void _openPhotoPickerSheet(BuildContext context) {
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
              'Unggah Foto Profil',
              style:
                  AppTheme.jakarta(fontSize: 18, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 6),
            Text(
              'Foto profil akan tampil di akun Anda dan sertifikat kelulusan PDF.',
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
              subtitle: const Text('Buka kamera perangkat'),
              onTap: () {
                Navigator.pop(ctx);
                _pickAvatar(context, ImageSource.camera);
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
              subtitle: const Text('Pilih foto dari penyimpanan galeri'),
              onTap: () {
                Navigator.pop(ctx);
                _pickAvatar(context, ImageSource.gallery);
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

  void _editSingleField(
    BuildContext context, {
    required String title,
    required String label,
    required String initialValue,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    required Future<bool> Function(String val) onSave,
  }) {
    final ctrl = TextEditingController(text: initialValue);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style:
                  AppTheme.jakarta(fontSize: 18, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: ctrl,
              autofocus: true,
              keyboardType: keyboardType,
              decoration: InputDecoration(
                labelText: label,
                hintText: hint,
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: () async {
                final val = ctrl.text.trim();
                if (val.isEmpty) return;
                final ok = await onSave(val);
                if (!ctx.mounted) return;
                if (ok) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Perubahan profil berhasil disimpan!'),
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                          'Email sudah digunakan akun lain. Gunakan email berbeda.'),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.check_rounded),
              label: const Text('Simpan Perubahan'),
            ),
          ],
        ),
      ),
    );
  }

  void _editFullProfileSheet(BuildContext context) {
    final auth = context.read<AuthProvider>();
    final user = auth.currentUser;

    final nameCtrl =
        TextEditingController(text: user?.name ?? 'Mahasiswa SobatTI');
    final emailCtrl =
        TextEditingController(text: user?.email ?? 'mahasiswa@ranah.id');
    final campusCtrl = TextEditingController(text: auth.institution);
    final prodiCtrl = TextEditingController(text: auth.studyProgram);
    String selectedLevel =
        user?.studentLevel ?? 'Peserta Program Informatika';

    const levels = [
      'Peserta Program Informatika',
      'Software Engineering Track',
      'Data Science & AI Track',
      'Cyber Security Track',
    ];
    if (!levels.contains(selectedLevel)) {
      selectedLevel = levels.first;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Edit Profil Lengkap',
                  style: AppTheme.jakarta(
                      fontSize: 18, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Nama Lengkap (Tercetak di Sertifikat)'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Email Aktif'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: selectedLevel,
                  decoration:
                      const InputDecoration(labelText: 'Jalur Spesialisasi'),
                  items: levels
                      .map((l) => DropdownMenuItem(value: l, child: Text(l)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setModal(() => selectedLevel = v);
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: campusCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Instansi / Organisasi / Kampus',
                    hintText: 'Contoh: Global Tech Academy',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: prodiCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Bidang Minat Keahlian',
                    hintText: 'Contoh: Full-Stack & Cloud Architecture',
                  ),
                ),
                const SizedBox(height: 18),
                ElevatedButton.icon(
                  onPressed: () async {
                    if (nameCtrl.text.trim().isEmpty ||
                        emailCtrl.text.trim().isEmpty) {
                      return;
                    }
                    final ok = await auth.updateProfile(
                      name: nameCtrl.text,
                      email: emailCtrl.text,
                      studentLevel: selectedLevel,
                      institution: campusCtrl.text,
                      studyProgram: prodiCtrl.text,
                    );
                    if (!ctx.mounted) return;
                    if (ok) {
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Profil berhasil diperbarui!'),
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Email tersebut sudah terdaftar.'),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.save_rounded),
                  label: const Text('Simpan Semua Data'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _changePasswordSheet(BuildContext context) {
    final passCtrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Ubah Kata Sandi Akun',
              style:
                  AppTheme.jakarta(fontSize: 18, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: passCtrl,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Kata Sandi Baru (Minimal 6 karakter)',
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () async {
                if (passCtrl.text.trim().length < 6) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Kata sandi minimal 6 karakter.'),
                    ),
                  );
                  return;
                }
                await context.read<AuthProvider>().changePassword(passCtrl.text);
                if (!ctx.mounted) return;
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Kata sandi berhasil diperbarui!'),
                  ),
                );
              },
              child: const Text('Perbarui Kata Sandi'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final user = auth.currentUser;

    final displayName = user?.name ?? 'Mahasiswa SobatTI';
    final displayEmail = user?.email ?? 'mahasiswa@ranah.id';
    final statusLabel = user?.studentLevel ?? 'Peserta Program Informatika';
    final initial =
        displayName.isNotEmpty ? displayName[0].toUpperCase() : 'R';

    final avatarFile =
        auth.avatarPath.isNotEmpty ? File(auth.avatarPath) : null;
    final hasValidAvatar = avatarFile != null && avatarFile.existsSync();

    final cardBg = isDark ? AppColors.cyberCard : Colors.white;
    final cardBorder =
        isDark ? AppColors.cyberBorder : const Color(0xFFE6E2D6);

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 32),
        child: Column(
          children: [
            // Top Navy Banner + Overlapping Avatar with Camera/Gallery Upload Badge
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Container(
                  height: MediaQuery.of(context).padding.top + 112,
                  width: double.infinity,
                  padding: EdgeInsets.fromLTRB(
                    16,
                    MediaQuery.of(context).padding.top + 10,
                    16,
                    0,
                  ),
                  decoration: const BoxDecoration(
                    color: AppColors.midnightNavy,
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(28),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InkWell(
                        onTap: () => Navigator.pop(context),
                        borderRadius: BorderRadius.circular(22),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.chevron_left_rounded,
                            color: AppColors.midnightNavy,
                            size: 26,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Padding(
                        padding: const EdgeInsets.only(top: 7),
                        child: Text(
                          'Detail Profil',
                          style: AppTheme.jakarta(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const Spacer(),
                      TextButton.icon(
                        onPressed: () => _editFullProfileSheet(context),
                        icon: const Icon(
                          Icons.edit_note_rounded,
                          color: AppColors.champagneGold,
                          size: 20,
                        ),
                        label: Text(
                          'Edit Semua',
                          style: AppTheme.jakarta(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.champagneGold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  bottom: -46,
                  child: GestureDetector(
                    onTap: () => _openPhotoPickerSheet(context),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: 94,
                          height: 94,
                          decoration: BoxDecoration(
                            color: AppColors.midnightNavy,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.champagneGold,
                              width: 3,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.16),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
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
                                    fontSize: 34,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.champagneGold,
                                  ),
                                ),
                        ),
                        Positioned(
                          right: -2,
                          bottom: 0,
                          child: Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.midnightNavy,
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.14),
                                  blurRadius: 6,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.camera_alt_rounded,
                              size: 17,
                              color: AppColors.midnightNavy,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 56),

            // Centered Name + Status Pill
            Text(
              displayName,
              style: AppTheme.jakarta(
                fontSize: 21,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.cyberCard
                    : const Color(0xFFECEAE2),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                statusLabel,
                style: AppTheme.jakarta(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: isDark
                      ? AppColors.champagneGold
                      : AppColors.slateMuted,
                ),
              ),
            ),
            const SizedBox(height: 22),

            // Editable Field Cards
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Column(
                children: [
                  _profileFieldCard(
                    cardBg: cardBg,
                    cardBorder: cardBorder,
                    isDark: isDark,
                    icon: Icons.add_a_photo_outlined,
                    title: 'Foto Profil (Kamera / Galeri)',
                    subtitle: hasValidAvatar
                        ? 'Foto terpasang • Ketuk untuk ganti dari Kamera/Galeri'
                        : 'Ketuk untuk unggah foto dari Kamera atau Galeri',
                    onTap: () => _openPhotoPickerSheet(context),
                  ),
                  const SizedBox(height: 12),
                  _profileFieldCard(
                    cardBg: cardBg,
                    cardBorder: cardBorder,
                    isDark: isDark,
                    icon: Icons.person_outline_rounded,
                    title: 'Nama Lengkap Peserta',
                    subtitle: displayName,
                    onTap: () => _editSingleField(
                      context,
                      title: 'Ubah Nama Lengkap',
                      label: 'Nama Lengkap (Tercetak di Sertifikat)',
                      initialValue: displayName,
                      hint: 'Contoh: Mahasiswa SobatTI',
                      onSave: (val) => auth.updateProfile(
                        name: val,
                        email: displayEmail,
                        studentLevel: statusLabel,
                        institution: auth.institution,
                        studyProgram: auth.studyProgram,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _profileFieldCard(
                    cardBg: cardBg,
                    cardBorder: cardBorder,
                    isDark: isDark,
                    icon: Icons.mail_outline_rounded,
                    title: 'Email Aktif',
                    subtitle: displayEmail,
                    onTap: () => _editSingleField(
                      context,
                      title: 'Ubah Alamat Email',
                      label: 'Email Aktif',
                      initialValue: displayEmail,
                      hint: 'mahasiswa@ranah.id',
                      keyboardType: TextInputType.emailAddress,
                      onSave: (val) => auth.updateProfile(
                        name: displayName,
                        email: val,
                        studentLevel: statusLabel,
                        institution: auth.institution,
                        studyProgram: auth.studyProgram,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _profileFieldCard(
                    cardBg: cardBg,
                    cardBorder: cardBorder,
                    isDark: isDark,
                    icon: Icons.apartment_rounded,
                    title: 'Instansi / Organisasi / Kampus',
                    subtitle: auth.institution.isEmpty
                        ? 'Belum diatur'
                        : auth.institution,
                    onTap: () => _editSingleField(
                      context,
                      title: 'Atur Instansi / Organisasi',
                      label: 'Nama Instansi / Organisasi',
                      initialValue: auth.institution,
                      hint: 'Contoh: Global Tech Academy',
                      onSave: (val) => auth.updateProfile(
                        name: displayName,
                        email: displayEmail,
                        studentLevel: statusLabel,
                        institution: val,
                        studyProgram: auth.studyProgram,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _profileFieldCard(
                    cardBg: cardBg,
                    cardBorder: cardBorder,
                    isDark: isDark,
                    icon: Icons.auto_awesome_outlined,
                    title: 'Fokus Spesialisasi',
                    subtitle: auth.studyProgram.isEmpty
                        ? 'Belum diatur'
                        : auth.studyProgram,
                    onTap: () => _editSingleField(
                      context,
                      title: 'Atur Fokus Spesialisasi',
                      label: 'Fokus Spesialisasi',
                      initialValue: auth.studyProgram,
                      hint: 'Contoh: Software Engineering & AI',
                      onSave: (val) => auth.updateProfile(
                        name: displayName,
                        email: displayEmail,
                        studentLevel: statusLabel,
                        institution: auth.institution,
                        studyProgram: val,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _profileFieldCard(
                    cardBg: cardBg,
                    cardBorder: cardBorder,
                    isDark: isDark,
                    icon: Icons.lock_outline_rounded,
                    title: 'Keamanan & Kata Sandi',
                    subtitle: 'Ketuk untuk mengubah kata sandi akun',
                    onTap: () => _changePasswordSheet(context),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _profileFieldCard({
    required Color cardBg,
    required Color cardBorder,
    required bool isDark,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: cardBg,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: cardBorder, width: 1.2),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 24,
                color: isDark ? AppColors.champagneGold : AppColors.midnightNavy,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTheme.jakarta(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppTheme.jakarta(
                        fontSize: 12.5,
                        color: AppColors.slateMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 22,
                color: isDark ? Colors.white70 : AppColors.slateMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
