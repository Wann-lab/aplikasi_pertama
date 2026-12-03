import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:aplikasi_pertama/main.dart';
import 'package:aplikasi_pertama/providers/admin_provider.dart';
import 'package:aplikasi_pertama/providers/auth_provider.dart';
import 'package:aplikasi_pertama/providers/curriculum_provider.dart';
import 'package:aplikasi_pertama/providers/quiz_provider.dart';
import 'package:aplikasi_pertama/providers/theme_provider.dart';

void main() {
  testWidgets('SobatTIApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => CurriculumProvider()),
          ChangeNotifierProvider(create: (_) => QuizProvider()),
          ChangeNotifierProvider(create: (_) => AdminProvider()),
        ],
        child: const SobatTIApp(),
      ),
    );
    await tester.pump();
    expect(find.byType(SobatTIApp), findsOneWidget);
  });
}
