import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/neo_brutal_card.dart';

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final _emailCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _codeCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleAdminLogin() async {
    setState(() => _loading = true);
    final ok = await context
        .read<AuthProvider>()
        .loginAdmin(_emailCtrl.text, _codeCtrl.text);
    if (!mounted) return;
    setState(() => _loading = false);

    if (ok) {
      Navigator.pushNamedAndRemoveUntil(
          context, '/admin-dashboard', (route) => false);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'ID Admin atau kata sandi pengelola tidak valid.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Portal Pengelola Platform')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: NeoBrutalCard(
              padding: const EdgeInsets.all(22),
              child: Column(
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
                        child: const Icon(Icons.admin_panel_settings_rounded,
                            color: AppColors.champagneGold, size: 28),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Administrator SobatTI',
                              style: AppTheme.jakarta(
                                  fontSize: 18, fontWeight: FontWeight.w800),
                            ),
                            Text(
                              'Manajemen Materi, Bank Soal & Sertifikasi',
                              style: AppTheme.jakarta(
                                  fontSize: 12.5, color: AppColors.slateMuted),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _emailCtrl,
                    decoration: const InputDecoration(
                      labelText: 'ID Admin',
                      hintText: 'admin',
                      prefixIcon: Icon(Icons.badge_outlined),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _codeCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Kata Sandi Admin',
                      hintText: 'Masukkan kata sandi pengelola',
                      prefixIcon: Icon(Icons.vpn_key_outlined),
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: _loading ? null : _handleAdminLogin,
                    icon: const Icon(Icons.shield_rounded),
                    label: Text(
                        _loading ? 'Memverifikasi...' : 'Masuk Dashboard Admin'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
