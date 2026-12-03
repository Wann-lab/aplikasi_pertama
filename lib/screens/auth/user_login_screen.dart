import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';

class UserLoginScreen extends StatefulWidget {
  const UserLoginScreen({super.key});

  @override
  State<UserLoginScreen> createState() => _UserLoginScreenState();
}

class _UserLoginScreenState extends State<UserLoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscurePassword = true;
  bool _loading = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text.trim();
    if (email.isEmpty || pass.isEmpty) {
      _showMsg('Masukkan email/ID dan kata sandi terlebih dahulu.');
      return;
    }

    setState(() => _loading = true);
    final role = await context.read<AuthProvider>().loginUnified(email, pass);
    if (!mounted) return;
    setState(() => _loading = false);

    if (role == 'user') {
      Navigator.pushReplacementNamed(context, '/home');
    } else if (role == 'admin') {
      Navigator.pushReplacementNamed(context, '/admin-dashboard');
    } else {
      _showMsg(
          'Email/ID atau kata sandi tidak sesuai. Periksa kembali atau gunakan Lupa Kata Sandi.');
    }
  }

  Future<void> _handleSocialLogin(String providerName) async {
    setState(() => _loading = true);
    final email = providerName == 'Google'
        ? 'mahasiswa@ranah.id'
        : 'sobatti.setiawan@facebook.com';
    const name = 'Mahasiswa SobatTI';

    final ok = await context.read<AuthProvider>().loginWithSocial(
          name: name,
          email: email,
          provider: providerName,
        );
    if (!mounted) return;
    setState(() => _loading = false);

    if (ok) {
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      _showMsg('Gagal masuk menggunakan $providerName.');
    }
  }

  void _showMsg(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  void _openForgotPasswordSheet() {
    final activeEmail = context.read<AuthProvider>().currentUser?.email ??
        _emailCtrl.text.trim();
    final emailResetCtrl = TextEditingController(
        text: activeEmail.isNotEmpty ? activeEmail : 'mahasiswa@ranah.id');
    final newPassCtrl = TextEditingController();
    final confirmPassCtrl = TextEditingController();
    bool obscureNew = true;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Padding(
          padding: EdgeInsets.fromLTRB(
            22,
            22,
            22,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.midnightNavy,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.lock_reset_rounded,
                        color: AppColors.champagneGold,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Atur Ulang Kata Sandi',
                            style: AppTheme.jakarta(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Text(
                            'Gunakan email aktif atau email yang telah didaftarkan',
                            style: AppTheme.jakarta(
                              fontSize: 12,
                              color: AppColors.slateMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                TextField(
                  controller: emailResetCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email Aktif / Terdaftar',
                    hintText: 'mahasiswa@ranah.id',
                    prefixIcon: Icon(Icons.mail_outline_rounded),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: newPassCtrl,
                  obscureText: obscureNew,
                  decoration: InputDecoration(
                    labelText: 'Kata Sandi Baru',
                    hintText: 'Minimal 6 karakter',
                    prefixIcon: const Icon(Icons.lock_outline_rounded),
                    suffixIcon: IconButton(
                      icon: Icon(
                        obscureNew
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                      onPressed: () =>
                          setModal(() => obscureNew = !obscureNew),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: confirmPassCtrl,
                  obscureText: obscureNew,
                  decoration: const InputDecoration(
                    labelText: 'Konfirmasi Kata Sandi Baru',
                    prefixIcon: Icon(Icons.check_circle_outline_rounded),
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.midnightNavy,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () async {
                      final email = emailResetCtrl.text.trim();
                      final newPass = newPassCtrl.text.trim();
                      final confirm = confirmPassCtrl.text.trim();

                      if (email.isEmpty || newPass.isEmpty) {
                        _showMsg('Lengkapi email dan kata sandi baru.');
                        return;
                      }
                      if (newPass.length < 6) {
                        _showMsg('Kata sandi baru minimal 6 karakter.');
                        return;
                      }
                      if (newPass != confirm) {
                        _showMsg('Konfirmasi kata sandi tidak cocok.');
                        return;
                      }

                      final ok = await context.read<AuthProvider>().resetPassword(
                            email: email,
                            newPassword: newPass,
                          );
                      if (!ctx.mounted) return;
                      if (ok) {
                        _emailCtrl.text = email;
                        _passCtrl.text = newPass;
                        Navigator.pop(ctx);
                        _showMsg(
                            'Kata sandi untuk $email berhasil diperbarui! Silakan masuk.');
                      } else {
                        _showMsg(
                            'Email belum terdaftar di sistem. Silakan daftar akun baru terlebih dahulu.');
                      }
                    },
                    child: const Text('Simpan Kata Sandi Baru'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openSignUpSheet() {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    String selectedLevel = 'Mahasiswa Informatika';
    String? errorMsg;
    bool submitting = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Padding(
          padding: EdgeInsets.fromLTRB(
            22,
            22,
            22,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Buat Akun SobatTI',
                  style: AppTheme.jakarta(
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Mulai perjalanan belajar 16 pertemuan & sertifikasi global.',
                  style: AppTheme.jakarta(
                    fontSize: 12.5,
                    color: AppColors.slateMuted,
                  ),
                ),
                if (errorMsg != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEE2E2),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFEF4444)),
                    ),
                    child: Text(
                      errorMsg!,
                      style: AppTheme.jakarta(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF991B1B),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nama Lengkap (Tercetak di Sertifikat)',
                    hintText: 'Contoh: Mahasiswa SobatTI',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email Aktif',
                    hintText: 'nama@gmail.com',
                    prefixIcon: Icon(Icons.mail_outline_rounded),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: passCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Kata Sandi',
                    hintText: 'Minimal 6 karakter',
                    prefixIcon: Icon(Icons.lock_outline_rounded),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: selectedLevel,
                  decoration: const InputDecoration(
                    labelText: 'Profil Pembelajar',
                    prefixIcon: Icon(Icons.workspace_premium_outlined),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'Mahasiswa Informatika',
                      child: Text('Mahasiswa Informatika'),
                    ),
                    DropdownMenuItem(
                      value: 'Peserta Program Informatika',
                      child: Text('Peserta Program Informatika'),
                    ),
                    DropdownMenuItem(
                      value: 'Software Engineering Track',
                      child: Text('Software Engineering Track'),
                    ),
                    DropdownMenuItem(
                      value: 'Data Science & AI Track',
                      child: Text('Data Science & AI Track'),
                    ),
                    DropdownMenuItem(
                      value: 'Cyber Security Track',
                      child: Text('Cyber Security Track'),
                    ),
                  ],
                  onChanged: (v) {
                    if (v != null) setModal(() => selectedLevel = v);
                  },
                ),
                const SizedBox(height: 18),
                SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.midnightNavy,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: submitting
                        ? null
                        : () async {
                            final name = nameCtrl.text.trim();
                            final email = emailCtrl.text.trim();
                            final pass = passCtrl.text.trim();
                            if (name.isEmpty || email.isEmpty || pass.length < 6) {
                              setModal(() {
                                errorMsg =
                                    'Isi nama lengkap, email, dan kata sandi minimal 6 karakter.';
                              });
                              return;
                            }
                            setModal(() {
                              errorMsg = null;
                              submitting = true;
                            });
                            final ok = await context
                                .read<AuthProvider>()
                                .registerUser(
                                  name: name,
                                  email: email,
                                  password: pass,
                                  studentLevel: selectedLevel,
                                );
                            if (!ctx.mounted) return;
                            setModal(() => submitting = false);
                            if (ok) {
                              Navigator.pop(ctx);
                              if (!mounted) return;
                              Navigator.pushReplacementNamed(context, '/home');
                            } else {
                              setModal(() {
                                errorMsg =
                                    'Email "$email" sudah terdaftar. Gunakan email lain atau masuk langsung.';
                              });
                            }
                          },
                    child: submitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: AppColors.champagneGold,
                            ),
                          )
                        : const Text('Daftar & Mulai Belajar'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openHelpCenterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 28),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.midnightNavy,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.support_agent_rounded,
                      color: AppColors.champagneGold,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pusat Bantuan SobatTI',
                          style: AppTheme.jakarta(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          'Panduan akses akun & keamanan pengguna',
                          style: AppTheme.jakarta(
                            fontSize: 12,
                            color: AppColors.slateMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _helpTile(
                icon: Icons.login_rounded,
                title: '1. Masuk ke Akun Pengguna atau Pengelola',
                desc:
                    'Masukkan alamat email terdaftar (contoh: mahasiswa@ranah.id) beserta kata sandi Anda pada form masuk.',
              ),
              const SizedBox(height: 10),
              _helpTile(
                icon: Icons.lock_reset_rounded,
                title: '2. Pemulihan & Ubah Kata Sandi',
                desc:
                    'Ketuk "Lupa Kata Sandi?" untuk mengatur ulang sandi menggunakan email aktif atau email yang sudah terdaftar.',
              ),
              const SizedBox(height: 10),
              _helpTile(
                icon: Icons.visibility_rounded,
                title: '3. Mode Ramah Mata',
                desc:
                    'Ketuk ikon mata di sudut kiri atas untuk memperbesar ukuran teks dan kontras tampilan agar lebih nyaman dibaca.',
              ),
              const SizedBox(height: 10),
              _helpTile(
                icon: Icons.mail_outline_rounded,
                title: '4. Kontak Pengelola Platform',
                desc:
                    'Butuh bantuan teknis lebih lanjut? Hubungi tim pengelola melalui email admin@sobatti.id.',
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.midnightNavy,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Mengerti'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _helpTile({
    required IconData icon,
    required String title,
    required String desc,
  }) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AppColors.softGold.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.champagneGold.withValues(alpha: 0.55),
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.midnightNavy),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTheme.jakarta(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.midnightNavy,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  desc,
                  style: AppTheme.jakarta(
                    fontSize: 12,
                    height: 1.4,
                    color: AppColors.inkDark,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProv = context.watch<ThemeProvider>();
    final isEasy = themeProv.isEasyMode;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Top Bar: Symbol-only Mode Ramah Mata (left) + Pusat Bantuan (right)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Tooltip(
                        message: isEasy
                            ? 'Mode Ramah Mata: Aktif'
                            : 'Mode Ramah Mata',
                        child: Material(
                          color: isEasy
                              ? AppColors.midnightNavy
                              : (isDark
                                  ? AppColors.cyberCard
                                  : Colors.white),
                          shape: const CircleBorder(),
                          elevation: 2,
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () => themeProv.toggleEasyMode(!isEasy),
                            child: Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isEasy
                                      ? AppColors.champagneGold
                                      : const Color(0xFFD5D1C4),
                                  width: 1.5,
                                ),
                              ),
                              child: Icon(
                                Icons.visibility_rounded,
                                size: 22,
                                color: isEasy
                                    ? AppColors.champagneGold
                                    : (isDark
                                        ? Colors.white
                                        : AppColors.midnightNavy),
                              ),
                            ),
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: _openHelpCenterSheet,
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 13, vertical: 8),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.cyberCard
                                : Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isDark
                                  ? AppColors.cyberBorder
                                  : const Color(0xFFD5D1C4),
                              width: 1.2,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.help_outline_rounded,
                                size: 17,
                                color: AppColors.champagneGold,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Bantuan',
                                style: AppTheme.jakarta(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                  color: isDark
                                      ? Colors.white
                                      : AppColors.midnightNavy,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),

                  // App Brand Emblem (SobatTI)
                  Center(
                    child: Column(
                      children: [
                        Container(
                          width: 78,
                          height: 78,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Color(0xFF0F203E),
                                Color(0xFF1D3A6E),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: AppColors.champagneGold,
                              width: 2.2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.midnightNavy
                                    .withValues(alpha: 0.22),
                                blurRadius: 18,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              const Icon(
                                Icons.terminal_rounded,
                                size: 40,
                                color: AppColors.champagneGold,
                              ),
                              Positioned(
                                right: 12,
                                bottom: 12,
                                child: Container(
                                  width: 10,
                                  height: 10,
                                  decoration: const BoxDecoration(
                                    color: AppColors.emeraldPass,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Sobat',
                              style: AppTheme.jakarta(
                                fontSize: 30,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.6,
                                color: isDark
                                    ? Colors.white
                                    : AppColors.midnightNavy,
                              ),
                            ),
                            Text(
                              'TI',
                              style: AppTheme.jakarta(
                                fontSize: 30,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.6,
                                color: AppColors.champagneGold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Global Informatics Mastery & Certification',
                          textAlign: TextAlign.center,
                          style: AppTheme.jakarta(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.slateMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 26),

                  // Email Field (placeholder: mahasiswa@ranah.id)
                  Text(
                    'Email atau ID Akun',
                    style: AppTheme.jakarta(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white : AppColors.midnightNavy,
                    ),
                  ),
                  const SizedBox(height: 7),
                  TextField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    style: AppTheme.jakarta(fontSize: 14.5),
                    decoration: InputDecoration(
                      hintText: 'mahasiswa@ranah.id',
                      prefixIcon: const Icon(
                        Icons.mail_outline_rounded,
                        size: 20,
                        color: AppColors.slateMuted,
                      ),
                      filled: true,
                      fillColor:
                          isDark ? AppColors.cyberCard : Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 15),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(
                          color: isDark
                              ? AppColors.cyberBorder
                              : const Color(0xFFD5D1C4),
                          width: 1.3,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(
                          color: isDark
                              ? AppColors.cyberBorder
                              : const Color(0xFFD5D1C4),
                          width: 1.3,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: AppColors.midnightNavy,
                          width: 1.8,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Password Field
                  Text(
                    'Kata Sandi',
                    style: AppTheme.jakarta(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white : AppColors.midnightNavy,
                    ),
                  ),
                  const SizedBox(height: 7),
                  TextField(
                    controller: _passCtrl,
                    obscureText: _obscurePassword,
                    style: AppTheme.jakarta(fontSize: 14.5),
                    onSubmitted: (_) => _handleLogin(),
                    decoration: InputDecoration(
                      hintText: 'Masukkan kata sandi',
                      prefixIcon: const Icon(
                        Icons.lock_outline_rounded,
                        size: 20,
                        color: AppColors.slateMuted,
                      ),
                      suffixIcon: IconButton(
                        onPressed: () => setState(
                            () => _obscurePassword = !_obscurePassword),
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          size: 20,
                          color: AppColors.slateMuted,
                        ),
                      ),
                      filled: true,
                      fillColor:
                          isDark ? AppColors.cyberCard : Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 15),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(
                          color: isDark
                              ? AppColors.cyberBorder
                              : const Color(0xFFD5D1C4),
                          width: 1.3,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(
                          color: isDark
                              ? AppColors.cyberBorder
                              : const Color(0xFFD5D1C4),
                          width: 1.3,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: AppColors.midnightNavy,
                          width: 1.8,
                        ),
                      ),
                    ),
                  ),

                  // Forgot Password Link
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: _openForgotPasswordSheet,
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 4, vertical: 6),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        'Lupa Kata Sandi?',
                        style: AppTheme.jakarta(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? AppColors.champagneGold
                              : AppColors.midnightNavy,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Primary Sign In Button
                  SizedBox(
                    height: isEasy ? 56 : 52,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.midnightNavy,
                        foregroundColor: Colors.white,
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: const BorderSide(
                            color: AppColors.champagneGold,
                            width: 1.4,
                          ),
                        ),
                      ),
                      onPressed: _loading ? null : _handleLogin,
                      child: _loading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: AppColors.champagneGold,
                              ),
                            )
                          : Text(
                              'Masuk ke Akun',
                              style: AppTheme.jakarta(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 22),

                  // Divider "Atau masuk dengan"
                  Row(
                    children: [
                      Expanded(
                        child: Divider(
                          color: isDark
                              ? Colors.white24
                              : const Color(0xFFD5D1C4),
                          thickness: 1,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          'Atau masuk dengan',
                          style: AppTheme.jakarta(
                            fontSize: 12,
                            color: AppColors.slateMuted,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Divider(
                          color: isDark
                              ? Colors.white24
                              : const Color(0xFFD5D1C4),
                          thickness: 1,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Matching Circular Google & Facebook Buttons (Reference Screenshot Style)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _circularSocialButton(
                        tooltip: 'Masuk dengan Google',
                        onTap: () => _handleSocialLogin('Google'),
                        child: const SizedBox(
                          width: 26,
                          height: 26,
                          child: CustomPaint(
                            painter: _GoogleLogoPainter(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 20),
                      _circularSocialButton(
                        tooltip: 'Masuk dengan Facebook',
                        onTap: () => _handleSocialLogin('Facebook'),
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: const BoxDecoration(
                            color: Color(0xFF1877F2),
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: const Text(
                            'f',
                            style: TextStyle(
                              fontFamily: 'Roboto',
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              height: 1.05,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Bottom Sign Up Prompt
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Belum punya akun? ',
                        style: AppTheme.jakarta(
                          fontSize: 13,
                          color: AppColors.slateMuted,
                        ),
                      ),
                      GestureDetector(
                        onTap: _openSignUpSheet,
                        child: Text(
                          'Daftar Sekarang >',
                          style: AppTheme.jakarta(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: isDark
                                ? AppColors.champagneGold
                                : const Color(0xFF1D4ED8),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _circularSocialButton({
    required String tooltip,
    required VoidCallback onTap,
    required Widget child,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.white,
        shape: const CircleBorder(),
        elevation: 4,
        shadowColor: Colors.black.withValues(alpha: 0.14),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: _loading ? null : onTap,
          child: Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(0xFFEAE6DA),
                width: 1,
              ),
            ),
            alignment: Alignment.center,
            child: child,
          ),
        ),
      ),
    );
  }
}

class _GoogleLogoPainter extends CustomPainter {
  const _GoogleLogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.42;
    final strokeWidth = size.width * 0.18;

    final rect = Rect.fromCircle(center: center, radius: radius);

    final redPaint = Paint()
      ..color = const Color(0xFFEA4335)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    final yellowPaint = Paint()
      ..color = const Color(0xFFFBBC05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    final greenPaint = Paint()
      ..color = const Color(0xFF34A853)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    final bluePaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    // Top-right to top-left Red arc
    canvas.drawArc(rect, -2.45, 1.85, false, redPaint);
    // Left Yellow arc
    canvas.drawArc(rect, 2.45, 1.38, false, yellowPaint);
    // Bottom Green arc
    canvas.drawArc(rect, 0.72, 1.73, false, greenPaint);
    // Right Blue arc
    canvas.drawArc(rect, -0.05, 0.80, false, bluePaint);

    // Horizontal Blue bar of G
    final barPaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..style = PaintingStyle.fill;
    canvas.drawRect(
      Rect.fromLTWH(
        center.dx,
        center.dy - strokeWidth * 0.48,
        radius + strokeWidth * 0.45,
        strokeWidth * 0.96,
      ),
      barPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
