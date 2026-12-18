import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? _currentUser;
  bool _isLoggedIn = false;

  UserModel? get currentUser => _currentUser;
  bool get isLoggedIn => _isLoggedIn;

  AuthProvider() {
    _seedDemoUsers();
    _checkLoginStatus();
  }

  void _seedDemoUsers() {
    final usersBox = Hive.box<UserModel>('users');
    if (usersBox.isEmpty) {
      final demoUser = UserModel(
        id: 'demo_user_1',
        email: 'demo@docucheck.fr',
        password: 'Demo1234!',
        fullName: 'Sara Benali',
        phone: '+33 6 12 34 56 78',
        createdAt: DateTime.now().subtract(const Duration(days: 60)),
      );
      usersBox.put(demoUser.id, demoUser);
    }
  }

  void _checkLoginStatus() {
    final box = Hive.box('settings');
    final userId = box.get('currentUserId');
    if (userId != null) {
      final usersBox = Hive.box<UserModel>('users');
      _currentUser = usersBox.get(userId);
      _isLoggedIn = _currentUser != null;
    }
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    final usersBox = Hive.box<UserModel>('users');

    for (var user in usersBox.values) {
      if (user.email == email && user.password == password) {
        _currentUser = user;
        _isLoggedIn = true;
        await Hive.box('settings').put('currentUserId', user.id);
        notifyListeners();
        return true;
      }
    }
    return false;
  }

  Future<bool> register(String fullName, String email, String password, String phone) async {
    final usersBox = Hive.box<UserModel>('users');

    // Check if email exists
    for (var user in usersBox.values) {
      if (user.email == email) {
        return false;
      }
    }

    final newUser = UserModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      email: email,
      password: password,
      fullName: fullName,
      phone: phone,
      createdAt: DateTime.now(),
    );

    await usersBox.put(newUser.id, newUser);
    _currentUser = newUser;
    _isLoggedIn = true;
    await Hive.box('settings').put('currentUserId', newUser.id);
    notifyListeners();
    return true;
  }

  Future<bool> resetPassword(String email, String newPassword) async {
    final usersBox = Hive.box<UserModel>('users');

    for (var user in usersBox.values) {
      if (user.email == email) {
        user.password = newPassword;
        await user.save();
        return true;
      }
    }
    return false;
  }

  Future<void> updateProfile(String fullName, String phone) async {
    if (_currentUser != null) {
      _currentUser!.fullName = fullName;
      _currentUser!.phone = phone;
      await _currentUser!.save();
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _currentUser = null;
    _isLoggedIn = false;
    await Hive.box('settings').delete('currentUserId');
    notifyListeners();
  }
}
