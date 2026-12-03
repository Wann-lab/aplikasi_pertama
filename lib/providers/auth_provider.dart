import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/app_constants.dart';
import '../models/app_models.dart';
import '../services/database_helper.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? _currentUser;
  AdminModel? _currentAdmin;
  String _activeRole = ''; // 'user', 'admin', or ''
  int _dailyStreak = 1;
  int _dailyTargetDone = 0;
  Set<String> _completedModules = {};
  Set<String> _unlockedPackages = {'PKG-FUND-12'};
  String _institution = '';
  String _studyProgram = '';
  String _avatarPath = '';

  UserModel? get currentUser => _currentUser;
  AdminModel? get currentAdmin => _currentAdmin;
  String get activeRole => _activeRole;
  bool get isLoggedIn => _activeRole.isNotEmpty;
  bool get isAdmin => _activeRole == 'admin';
  int get dailyStreak => _dailyStreak;
  int get dailyTargetDone => _dailyTargetDone;
  Set<String> get completedModules => _completedModules;
  Set<String> get unlockedPackages => _unlockedPackages;
  String get institution => _institution;
  String get studyProgram => _studyProgram;
  String get avatarPath => _avatarPath;

  Future<void> loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    _activeRole = prefs.getString(AppConstants.prefUserRole) ?? '';
    _dailyStreak = prefs.getInt(AppConstants.prefDailyStreak) ?? 1;
    _dailyTargetDone = prefs.getInt(AppConstants.prefDailyTargetDone) ?? 0;
    _institution = prefs.getString('pref_user_institution') ?? '';
    _studyProgram = prefs.getString('pref_user_study_program') ?? '';
    _avatarPath = prefs.getString('pref_user_avatar_path') ?? '';

    final compList = prefs.getStringList(AppConstants.prefCompletedModules) ?? [];
    _completedModules = compList.toSet();

    final pkgList =
        prefs.getStringList(AppConstants.prefUnlockedPackages) ?? ['PKG-FUND-12'];
    _unlockedPackages = pkgList.toSet();

    if (_activeRole == 'user') {
      final email = prefs.getString(AppConstants.prefUserEmail) ?? 'mahasiswa@ranah.id';
      final name = prefs.getString(AppConstants.prefUserName) ?? 'Mahasiswa SobatTI';
      final level =
          prefs.getString('pref_user_level') ?? 'Peserta Program Informatika';
      if (email.isNotEmpty) {
        final dbUser = await DatabaseHelper.instance.getUserByEmail(email);
        _currentUser = dbUser ??
            UserModel(
              name: name,
              email: email,
              password: '',
              studentLevel: level,
              createdAt: '',
            );
      }
    } else if (_activeRole == 'admin') {
      final email = prefs.getString(AppConstants.prefUserEmail) ?? 'admin';
      final name =
          prefs.getString(AppConstants.prefUserName) ?? 'Administrator SobatTI';
      _currentAdmin = AdminModel(
        name: name,
        email: email,
        accessCode: '',
        title: 'Lead Platform & Content Director',
      );
    }
    notifyListeners();
  }

  Future<void> updateAvatarPath(String path) async {
    _avatarPath = path;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('pref_user_avatar_path', path);
    notifyListeners();
  }

  Future<void> clearAvatar() async {
    _avatarPath = '';
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('pref_user_avatar_path');
    notifyListeners();
  }

  Future<bool> loginUser(String email, String password) async {
    final user = await DatabaseHelper.instance.loginUser(email, password);
    if (user == null) return false;
    _currentUser = user;
    _currentAdmin = null;
    _activeRole = 'user';

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.prefUserRole, 'user');
    await prefs.setString(AppConstants.prefUserEmail, user.email);
    await prefs.setString(AppConstants.prefUserName, user.name);
    await prefs.setString('pref_user_level', user.studentLevel);
    _institution = prefs.getString('pref_user_institution') ?? '';
    _studyProgram = prefs.getString('pref_user_study_program') ?? '';
    _avatarPath = prefs.getString('pref_user_avatar_path') ?? '';
    await _updateStreak(prefs);
    notifyListeners();
    return true;
  }

  Future<bool> registerUser({
    required String name,
    required String email,
    required String password,
    required String studentLevel,
  }) async {
    final created = await DatabaseHelper.instance.registerUser(
      UserModel(
        name: name.trim(),
        email: email.trim(),
        password: password.trim(),
        studentLevel: studentLevel,
        createdAt: DateTime.now().toIso8601String(),
      ),
    );
    if (created == null) return false;
    _currentUser = created;
    _currentAdmin = null;
    _activeRole = 'user';

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.prefUserRole, 'user');
    await prefs.setString(AppConstants.prefUserEmail, created.email);
    await prefs.setString(AppConstants.prefUserName, created.name);
    await prefs.setString('pref_user_level', created.studentLevel);
    notifyListeners();
    return true;
  }

  Future<bool> updateProfile({
    required String name,
    required String email,
    required String studentLevel,
    required String institution,
    required String studyProgram,
  }) async {
    final oldEmail = _currentUser?.email ?? 'mahasiswa@ranah.id';
    final ok = await DatabaseHelper.instance.updateUserProfile(
      oldEmail: oldEmail,
      newName: name,
      newEmail: email,
      studentLevel: studentLevel,
    );
    if (!ok) return false;

    _currentUser = UserModel(
      id: _currentUser?.id,
      name: name.trim(),
      email: email.trim(),
      password: _currentUser?.password ?? '',
      studentLevel: studentLevel.trim(),
      createdAt: _currentUser?.createdAt ?? '',
    );
    _institution = institution.trim();
    _studyProgram = studyProgram.trim();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.prefUserEmail, email.trim());
    await prefs.setString(AppConstants.prefUserName, name.trim());
    await prefs.setString('pref_user_level', studentLevel.trim());
    await prefs.setString('pref_user_institution', _institution);
    await prefs.setString('pref_user_study_program', _studyProgram);
    notifyListeners();
    return true;
  }

  Future<void> changePassword(String newPassword) async {
    final email = _currentUser?.email ?? 'mahasiswa@ranah.id';
    await DatabaseHelper.instance.updateUserPassword(email, newPassword);
    if (_currentUser != null) {
      _currentUser = UserModel(
        id: _currentUser!.id,
        name: _currentUser!.name,
        email: _currentUser!.email,
        password: newPassword.trim(),
        studentLevel: _currentUser!.studentLevel,
        createdAt: _currentUser!.createdAt,
      );
    }
    notifyListeners();
  }

  Future<bool> loginAdmin(String email, String accessCode) async {
    final admin = await DatabaseHelper.instance.loginAdmin(email, accessCode);
    if (admin == null) return false;
    _currentAdmin = admin;
    _currentUser = null;
    _activeRole = 'admin';

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.prefUserRole, 'admin');
    await prefs.setString(AppConstants.prefUserEmail, admin.email);
    await prefs.setString(AppConstants.prefUserName, admin.name);
    notifyListeners();
    return true;
  }

  Future<void> _updateStreak(SharedPreferences prefs) async {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final last = prefs.getString(AppConstants.prefLastStudyDate) ?? '';
    if (last != today) {
      _dailyStreak = last.isEmpty ? 1 : _dailyStreak + 1;
      _dailyTargetDone = 0;
      await prefs.setInt(AppConstants.prefDailyStreak, _dailyStreak);
      await prefs.setInt(AppConstants.prefDailyTargetDone, 0);
      await prefs.setString(AppConstants.prefLastStudyDate, today);
    }
  }

  Future<void> markModuleCompleted(String courseCode) async {
    if (_completedModules.contains(courseCode)) return;
    _completedModules.add(courseCode);
    _dailyTargetDone++;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
        AppConstants.prefCompletedModules, _completedModules.toList());
    await prefs.setInt(AppConstants.prefDailyTargetDone, _dailyTargetDone);
    notifyListeners();
  }

  Future<void> markCourseStudied(String courseCode) async {
    await markModuleCompleted(courseCode);
  }

  Future<void> unlockPackage(String packageCode) async {
    _unlockedPackages.add(packageCode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
        AppConstants.prefUnlockedPackages, _unlockedPackages.toList());
    notifyListeners();
  }

  Future<String?> redeemVoucher(String code) async {
    final email = _currentUser?.email ?? 'mahasiswa@ranah.id';
    final pkgCode = await DatabaseHelper.instance.redeemVoucher(code, email);
    if (pkgCode != null && pkgCode.isNotEmpty) {
      await unlockPackage(pkgCode);
    }
    return pkgCode;
  }

  Future<void> logout() async {
    _currentUser = null;
    _currentAdmin = null;
    _activeRole = '';
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.prefUserRole);
    notifyListeners();
  }

  /// Unified login for both Regular Users and Admins.
  Future<String?> loginUnified(String email, String passwordOrCode) async {
    final userOk = await loginUser(email, passwordOrCode);
    if (userOk) return 'user';

    final adminOk = await loginAdmin(email, passwordOrCode);
    if (adminOk) return 'admin';

    return null;
  }

  Future<bool> loginWithSocial({
    required String name,
    required String email,
    required String provider,
  }) async {
    final user = await DatabaseHelper.instance.loginOrRegisterSocialUser(
      name: name,
      email: email,
      provider: provider,
    );
    _currentUser = user;
    _currentAdmin = null;
    _activeRole = 'user';

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.prefUserRole, 'user');
    await prefs.setString(AppConstants.prefUserEmail, user.email);
    await prefs.setString(AppConstants.prefUserName, user.name);
    await prefs.setString('pref_user_level', user.studentLevel);
    await _updateStreak(prefs);
    notifyListeners();
    return true;
  }

  Future<bool> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    // If resetting the currently logged-in user email, update via DatabaseHelper as well
    final ok = await DatabaseHelper.instance.resetPasswordByEmail(
      email: cleanEmail,
      newPassword: newPassword,
    );
    if (ok &&
        _currentUser != null &&
        _currentUser!.email.trim().toLowerCase() == cleanEmail) {
      _currentUser = UserModel(
        id: _currentUser!.id,
        name: _currentUser!.name,
        email: _currentUser!.email,
        password: newPassword.trim(),
        studentLevel: _currentUser!.studentLevel,
        createdAt: _currentUser!.createdAt,
      );
      notifyListeners();
    }
    return ok;
  }
}
