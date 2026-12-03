import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/curriculum_provider.dart';
import '../../providers/quiz_provider.dart';
import 'user_home_screen.dart';
import 'mading_catalog_tab.dart';
import 'activity_tab.dart';
import 'account_tab.dart';

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final email = context.read<AuthProvider>().currentUser?.email ?? '';
      context.read<CurriculumProvider>().loadCurriculumData(userEmail: email);
      context.read<QuizProvider>().loadQuestionsAndHistory(userEmail: email);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pages = [
      UserHomeScreen(
        onNavigateTab: (idx) {
          setState(() => _currentIndex = idx);
        },
      ),
      const MadingCatalogTab(),
      const ActivityTab(),
      AccountTab(onSelectTab: (idx) => setState(() => _currentIndex = idx)),
    ];

    final navBg = isDark ? const Color(0xFF131D31) : Colors.white;

    return Scaffold(
      extendBody: false,
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: navBg,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.28 : 0.06),
              blurRadius: 14,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(
              children: [
                Expanded(child: _navItem(0, Icons.home_rounded, 'Home', isDark)),
                Expanded(
                    child: _navItem(
                        1, Icons.auto_stories_rounded, 'Mading', isDark)),
                Expanded(
                    child: _navItem(
                        2, Icons.analytics_rounded, 'Aktivitas', isDark)),
                Expanded(
                    child:
                        _navItem(3, Icons.more_horiz_rounded, 'Lainnya', isDark)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _navItem(int index, IconData icon, String label, bool isDark) {
    final selected = _currentIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.symmetric(horizontal: 3),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 7),
        decoration: selected
            ? BoxDecoration(
                color: AppColors.midnightNavy,
                borderRadius: BorderRadius.circular(20),
              )
            : null,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 21,
              color: selected
                  ? AppColors.champagneGold
                  : (isDark ? Colors.white60 : AppColors.slateMuted),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.jakarta(
                fontSize: 11,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                color: selected
                    ? AppColors.champagneGold
                    : (isDark ? Colors.white60 : AppColors.slateMuted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
