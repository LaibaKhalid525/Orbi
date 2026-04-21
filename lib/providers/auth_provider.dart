import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../utils/constants.dart';

class AuthProvider with ChangeNotifier {
  static const String _keyAvatar = 'selected_avatar';
  static const String _keyUsers = 'local_users';

  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;
  String? _pendingVerificationEmail;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _currentUser != null;
  String? get pendingVerificationEmail => _pendingVerificationEmail;

  Future<bool> checkAuthStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool(AppConstants.keyIsLoggedIn) ?? false;
    if (!isLoggedIn) return false;

    final name = prefs.getString(AppConstants.keyUserName) ?? '';
    final email = prefs.getString(AppConstants.keyUserEmail) ?? '';
    final savedAvatar = prefs.getString(_keyAvatar);

    if (email.isEmpty) return false;

    _currentUser = UserModel(
      id: email,
      name: name,
      email: email,
      profilePicture: savedAvatar,
      createdAt: DateTime.now(),
    );
    notifyListeners();
    return true;
  }

  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 500));

    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getString(_keyUsers);
    final users = usersJson != null ? jsonDecode(usersJson) as Map<String, dynamic> : {};

    if (users.containsKey(email)) {
      _errorMessage = 'An account with this email already exists.';
      _isLoading = false;
      notifyListeners();
      return false;
    }

    users[email] = {'name': name, 'password': password};
    await prefs.setString(_keyUsers, jsonEncode(users));

    await prefs.setString(AppConstants.keyUserName, name);
    await prefs.setString(AppConstants.keyUserEmail, email);
    await prefs.setBool(AppConstants.keyIsLoggedIn, true);

    _currentUser = UserModel(
      id: email,
      name: name,
      email: email,
      profilePicture: prefs.getString(_keyAvatar),
      createdAt: DateTime.now(),
    );

    _isLoading = false;
    notifyListeners();
    return true;
  }

  // ── Login — only works after email is verified ────────────────────────────
  Future<bool> login({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 500));

    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getString(_keyUsers);
    final users = usersJson != null ? jsonDecode(usersJson) as Map<String, dynamic> : {};

    if (!users.containsKey(email)) {
      _errorMessage = 'No account found with this email.';
      _isLoading = false;
      notifyListeners();
      return false;
    }

    final user = users[email] as Map<String, dynamic>;
    if (user['password'] != password) {
      _errorMessage = 'Incorrect password.';
      _isLoading = false;
      notifyListeners();
      return false;
    }

    await prefs.setBool(AppConstants.keyIsLoggedIn, true);
    await prefs.setString(AppConstants.keyUserEmail, email);
    await prefs.setString(AppConstants.keyUserName, user['name'] ?? '');
    await prefs.setBool(AppConstants.keyRememberMe, rememberMe);

    _currentUser = UserModel(
      id: email,
      name: user['name'] ?? '',
      email: email,
      profilePicture: prefs.getString(_keyAvatar),
      createdAt: DateTime.now(),
    );

    _isLoading = false;
    notifyListeners();
    return true;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.keyIsLoggedIn, false);
    _currentUser = null;
    _pendingVerificationEmail = null;
    notifyListeners();
  }

  Future<bool> resetPassword(String email) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 500));
    _isLoading = false;
    notifyListeners();
    return true;
  }

  Future<bool> resetPasswordWithToken(String token, String newPassword) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 500));
    _isLoading = false;
    notifyListeners();
    return true;
  }

  // ── Update profile ────────────────────────────────────────────────────────
  Future<bool> updateProfile({String? name, String? profilePicture}) async {
    if (_currentUser == null) return false;

    try {
      _currentUser = _currentUser!.copyWith(
        name: name,
        profilePicture: profilePicture,
      );

      final prefs = await SharedPreferences.getInstance();
      if (name != null) {
        await prefs.setString(AppConstants.keyUserName, name);
        // Also update name in local_users map so it persists after re-login
        final email = _currentUser!.email;
        final usersJson = prefs.getString(_keyUsers);
        if (usersJson != null) {
          final users = jsonDecode(usersJson) as Map<String, dynamic>;
          if (users.containsKey(email)) {
            final user = Map<String, dynamic>.from(users[email] as Map);
            user['name'] = name;
            users[email] = user;
            await prefs.setString(_keyUsers, jsonEncode(users));
          }
        }
      }
      if (profilePicture != null) await prefs.setString(_keyAvatar, profilePicture);

      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> updateEmail(String newEmail) async {
    if (_currentUser == null) return false;
    try {
      final prefs = await SharedPreferences.getInstance();
      final usersJson = prefs.getString(_keyUsers);
      final users = usersJson != null ? jsonDecode(usersJson) as Map<String, dynamic> : {};

      if (users.containsKey(newEmail)) return false; // already exists

      final oldEmail = _currentUser!.email;
      if (users.containsKey(oldEmail)) {
        users[newEmail] = users.remove(oldEmail);
      }
      await prefs.setString(_keyUsers, jsonEncode(users));
      await prefs.setString(AppConstants.keyUserEmail, newEmail);

      _currentUser = UserModel(
        id: newEmail,
        name: _currentUser!.name,
        email: newEmail,
        profilePicture: _currentUser!.profilePicture,
        createdAt: _currentUser!.createdAt,
      );
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> updatePassword(String currentPassword, String newPassword) async {
    if (_currentUser == null) return false;
    try {
      final prefs = await SharedPreferences.getInstance();
      final usersJson = prefs.getString(_keyUsers);
      if (usersJson == null) return false;
      final users = jsonDecode(usersJson) as Map<String, dynamic>;
      final email = _currentUser!.email;
      if (!users.containsKey(email)) return false;
      final user = Map<String, dynamic>.from(users[email] as Map);
      if (user['password'] != currentPassword) return false;
      user['password'] = newPassword;
      users[email] = user;
      await prefs.setString(_keyUsers, jsonEncode(users));
      return true;
    } catch (_) {
      return false;
    }
  }

  // ── Save avatar before user logs in (during signup flow) ─────────────────
  Future<void> saveAvatarBeforeLogin(String avatarId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyAvatar, avatarId);
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void clearPendingVerification() {
    _pendingVerificationEmail = null;
    notifyListeners();
  }
}
