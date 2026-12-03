import 'package:flutter/material.dart';
import '../core/app_constants.dart';
import '../models/app_models.dart';
import '../services/database_helper.dart';

class CurriculumProvider extends ChangeNotifier {
  List<CourseModel> _courses = [];
  List<ModuleModel> _modules = [];
  List<LearningPackageModel> _packages = [];
  List<ClassModel> _joinedClasses = [];

  String _searchQuery = '';
  int _selectedSemester = 0; // 0 = Semua Semester
  String _selectedRumpun = 'Semua Rumpun';
  bool _isLoading = false;

  List<CourseModel> get allCourses => _courses;
  List<ModuleModel> get modules => _modules;
  List<LearningPackageModel> get packages => _packages;
  List<ClassModel> get joinedClasses => _joinedClasses;
  String get searchQuery => _searchQuery;
  int get selectedSemester => _selectedSemester;
  String get selectedRumpun => _selectedRumpun;
  bool get isLoading => _isLoading;

  /// Gabungan Judul Besar (Rumpun Ilmu) bawaan + judul besar baru yang ditambahkan Admin
  List<String> get availableRumpunList {
    final result = List<String>.from(AppConstants.rumpunIlmuList);
    for (final c in _courses) {
      final r = c.rumpunIlmu.trim();
      if (r.isNotEmpty && !result.contains(r)) {
        result.add(r);
      }
    }
    return result;
  }

  List<String> get rumpunCategories =>
      availableRumpunList.where((r) => r != 'Semua Rumpun').toList();

  List<CourseModel> get filteredCourses {
    return _courses.where((c) {
      final matchesSearch = _searchQuery.isEmpty ||
          c.courseName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          c.courseCode.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          c.rumpunIlmu.toLowerCase().contains(_searchQuery.toLowerCase());

      final matchesSemester =
          _selectedSemester == 0 || c.semester == _selectedSemester;

      final matchesRumpun = _selectedRumpun == 'Semua Rumpun' ||
          c.rumpunIlmu == _selectedRumpun;

      return matchesSearch && matchesSemester && matchesRumpun;
    }).toList();
  }

  Future<void> loadCurriculumData({String userEmail = ''}) async {
    _isLoading = true;
    notifyListeners();

    _courses = await DatabaseHelper.instance.getAllCourses();
    _modules = await DatabaseHelper.instance.getAllModules();
    _packages = await DatabaseHelper.instance.getAllPackages();
    if (userEmail.isNotEmpty) {
      _joinedClasses =
          await DatabaseHelper.instance.getJoinedClasses(userEmail);
    }

    _isLoading = false;
    notifyListeners();
  }

  void setSearchQuery(String q) {
    _searchQuery = q;
    notifyListeners();
  }

  void setSelectedSemester(int sem) {
    _selectedSemester = sem;
    notifyListeners();
  }

  void setSelectedRumpun(String rumpun) {
    _selectedRumpun = rumpun;
    notifyListeners();
  }

  List<ModuleModel> modulesForCourse(String courseCode) {
    return _modules.where((m) => m.courseCode == courseCode).toList();
  }

  CourseModel? findCourse(String courseCode) {
    try {
      return _courses.firstWhere((c) => c.courseCode == courseCode);
    } catch (_) {
      return null;
    }
  }

  Future<bool> joinClassByCode(
      String code, String userEmail, String userName) async {
    final ok = await DatabaseHelper.instance.joinClass(code, userEmail, userName);
    if (ok) {
      _joinedClasses =
          await DatabaseHelper.instance.getJoinedClasses(userEmail);
      notifyListeners();
    }
    return ok;
  }
}
