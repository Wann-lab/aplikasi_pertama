import 'dart:math';
import 'package:flutter/material.dart';
import '../models/app_models.dart';
import '../services/api_quiz_service.dart';
import '../services/database_helper.dart';

class AdminProvider extends ChangeNotifier {
  Map<String, int> _stats = {
    'users': 0,
    'classes': 0,
    'vouchers': 0,
    'questions': 0,
  };
  List<ClassModel> _classes = [];
  List<LearningPackageModel> _packages = [];
  List<PackageVoucherModel> _vouchers = [];
  List<QuestionModel> _allQuestions = [];
  List<ModuleModel> _allModules = [];
  bool _isBusy = false;

  Map<String, int> get stats => _stats;
  List<ClassModel> get classes => _classes;
  List<LearningPackageModel> get packages => _packages;
  List<PackageVoucherModel> get vouchers => _vouchers;
  List<QuestionModel> get allQuestions => _allQuestions;
  List<ModuleModel> get allModules => _allModules;
  bool get isBusy => _isBusy;

  Future<void> loadAdminDashboard() async {
    _isBusy = true;
    notifyListeners();

    final rawStats = await DatabaseHelper.instance.getAdminStats();
    _stats = rawStats.map(
      (key, value) => MapEntry(key, (value as num?)?.toInt() ?? 0),
    );
    _classes = await DatabaseHelper.instance.getAllClasses();
    _packages = await DatabaseHelper.instance.getAllPackages();
    _vouchers = await DatabaseHelper.instance.getAllVouchers();
    _allQuestions =
        await DatabaseHelper.instance.getAllQuestions(includeDrafts: true);
    _allModules = await DatabaseHelper.instance.getAllModules();

    _isBusy = false;
    notifyListeners();
  }

  String generate6DigitCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final rnd = Random();
    return List.generate(6, (_) => chars[rnd.nextInt(chars.length)]).join();
  }

  Future<void> createClass({
    required String className,
    required String courseCode,
    required String lecturerName,
    required String description,
  }) async {
    final code = generate6DigitCode();
    await DatabaseHelper.instance.insertClass(ClassModel(
      classCode: code,
      className: className,
      courseCode: courseCode,
      lecturerName: lecturerName,
      description: description,
    ));
    await loadAdminDashboard();
  }

  Future<List<ClassMemberModel>> fetchMembers(String classCode) async {
    return await DatabaseHelper.instance.getClassMembers(classCode);
  }

  Future<void> createPackageAndVoucher({
    required String title,
    required String subtitle,
    required String tier,
    required List<String> courseCodes,
  }) async {
    final pkgCode = 'PKG-${generate6DigitCode()}';
    await DatabaseHelper.instance.insertPackage(LearningPackageModel(
      packageCode: pkgCode,
      title: title,
      subtitle: subtitle,
      tier: tier,
      priceLabel: tier == 'Pro' ? 'Voucher Pro' : 'Gratis',
      courseCodesCsv: courseCodes.join(','),
      badgeColorHex: tier == 'Pro' ? '0F203E' : '15803D',
    ));
    if (tier == 'Pro') {
      await DatabaseHelper.instance
          .createVoucher('PRO-${generate6DigitCode()}', pkgCode);
    }
    await loadAdminDashboard();
  }

  Future<String> generateNewVoucherForPackage(String packageCode) async {
    final vCode = 'RN-${generate6DigitCode()}';
    await DatabaseHelper.instance.createVoucher(vCode, packageCode);
    await loadAdminDashboard();
    return vCode;
  }

  Future<bool> saveCourse(
    CourseModel course, {
    bool isEdit = false,
    String? originalCourseCode,
  }) async {
    if (isEdit) {
      await DatabaseHelper.instance.updateCourse(
        course,
        originalCourseCode: originalCourseCode,
      );
      await loadAdminDashboard();
      return true;
    }
    final ok = await DatabaseHelper.instance.insertCourse(course);
    if (ok) {
      await loadAdminDashboard();
    }
    return ok;
  }

  Future<void> removeCourse(String courseCode) async {
    await DatabaseHelper.instance.deleteCourse(courseCode);
    await loadAdminDashboard();
  }

  Future<void> saveModule(ModuleModel module) async {
    if (module.id == null) {
      await DatabaseHelper.instance.insertModule(module);
    } else {
      await DatabaseHelper.instance.updateModule(module);
    }
    await loadAdminDashboard();
  }

  Future<void> removeModule(int id) async {
    await DatabaseHelper.instance.deleteModule(id);
    await loadAdminDashboard();
  }

  Future<void> saveQuestion(QuestionModel q) async {
    if (q.id == null) {
      await DatabaseHelper.instance.insertQuestion(q);
    } else {
      await DatabaseHelper.instance.updateQuestion(q);
    }
    await loadAdminDashboard();
  }

  Future<void> deleteQuestion(int id) async {
    await DatabaseHelper.instance.deleteQuestion(id);
    await loadAdminDashboard();
  }

  Future<int> importApiDrafts({
    required String source, // 'opentdb' or 'quizapi'
    required String courseCode,
    String apiKey = '',
  }) async {
    _isBusy = true;
    notifyListeners();

    final drafts = source == 'opentdb'
        ? await ApiQuizService.fetchFromOpenTdb(targetCourseCode: courseCode)
        : await ApiQuizService.fetchFromQuizApi(
            targetCourseCode: courseCode, apiKey: apiKey);

    for (final q in drafts) {
      await DatabaseHelper.instance.insertQuestion(q);
    }

    await loadAdminDashboard();
    return drafts.length;
  }
}
