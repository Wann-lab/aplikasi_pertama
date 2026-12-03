import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/app_constants.dart';
import 'core/app_theme.dart';
import 'providers/admin_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/curriculum_provider.dart';
import 'providers/quiz_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/admin/admin_dashboard_screen.dart';
import 'screens/auth/admin_login_screen.dart';
import 'screens/auth/user_login_screen.dart';
import 'screens/user/main_shell_screen.dart';
import 'services/database_helper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DatabaseHelper.instance.database;

  final themeProvider = ThemeProvider();
  await themeProvider.loadPreferences();

  final authProvider = AuthProvider();
  await authProvider.loadSession();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: themeProvider),
        ChangeNotifierProvider.value(value: authProvider),
        ChangeNotifierProvider(create: (_) => CurriculumProvider()),
        ChangeNotifierProvider(create: (_) => QuizProvider()),
        ChangeNotifierProvider(create: (_) => AdminProvider()),
      ],
      child: const SobatTIApp(),
    ),
  );
}

class SobatTIApp extends StatelessWidget {
  const SobatTIApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProv = context.watch<ThemeProvider>();
    final authProv = context.watch<AuthProvider>();

    String initialRoute = '/login';
    if (authProv.isLoggedIn) {
      initialRoute = authProv.isAdmin ? '/admin-dashboard' : '/home';
    }

    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.buildTheme(
        isDark: themeProv.isDarkMode,
        isEasyMode: themeProv.isEasyMode,
      ),
      builder: (context, child) {
        final media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(
            textScaler: TextScaler.linear(themeProv.textScaleFactor),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
      initialRoute: initialRoute,
      routes: {
        '/login': (_) => const UserLoginScreen(),
        '/admin-login': (_) => const AdminLoginScreen(),
        '/home': (_) => const MainShellScreen(),
        '/user-home': (_) => const MainShellScreen(),
        '/admin-dashboard': (_) => const AdminDashboardScreen(),
      },
    );
  }
}
