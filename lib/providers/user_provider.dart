import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:flutter/services.dart'; // Для загрузки JSON файла
import '../models/user.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserProvider with ChangeNotifier {
  final List<User> _users = [];
  User? _currentUser ;
  bool _isLoading = false;

  List<User> get users => _users;
  User? get currentUser  => _currentUser ;
  bool get isLoading => _isLoading;

  Future<void> loadUsers() async {
    _isLoading = true;
    notifyListeners();

    try {
      final String jsonString = await rootBundle.loadString('assets/accounts.json');
      final List<dynamic> jsonData = json.decode(jsonString);
      _users.clear();
      _users.addAll(jsonData.map((item) => User.fromJson(item)));
    } catch (e) {
      debugPrint('❗ Ошибка загрузки пользователей: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> registerUser (String username, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Запрет регистрации "admin"
      if (username.trim().toLowerCase() == 'admin') {
        debugPrint('❌ Логин "admin" нельзя зарегистрировать');
        return false;
      }

      final exists = _users.any((u) => u.username.trim().toLowerCase() == username.trim().toLowerCase());

      if (exists) {
        debugPrint('❌ Логин "$username" уже занят');
        return false;
      }

      final newUser  = User(
        username: username,
        password: password,
        role: 'user',
      );
      _users.add(newUser );
      await _saveUsers();
      debugPrint('✅ Зарегистрирован: $username');
      return true;
    } catch (e) {
      debugPrint('❌ Ошибка регистрации: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<User?> loginUser (String username, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final user = _users.firstWhere(
        (u) => u.username == username && u.password == password,
        orElse: () => User(username: '', password: '', role: ''),
      );

      if (user.username.isEmpty) return null;

      _currentUser  = user;
      return user;
    } catch (e) {
      debugPrint('❌ Ошибка входа: $e');
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _saveUsers() async {
    final String jsonString = json.encode(_users.map((u) => u.toJson()).toList());
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('accounts', jsonString);
  }

  Future<void> loadCurrentUser () async {
    // Загрузка текущего пользователя из SharedPreferences
  }

  Future<void> logout() async {
    // Логика выхода
  }
}