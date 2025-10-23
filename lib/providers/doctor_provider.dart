import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:flutter/services.dart'; // rootBundle
import '../models/doctor.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DoctorProvider with ChangeNotifier {
  final List<Doctor> _allDoctors = [];
  final List<Doctor> _displayedDoctors = [];
  final List<Doctor> _favorites = [];
  bool _isLoading = false;
  int _currentPage = 0;

  List<Doctor> get allDoctors => _allDoctors;
  List<Doctor> get displayedDoctors => _displayedDoctors;
  List<Doctor> get favorites => _favorites;
  bool get isLoading => _isLoading;

  Future<void> loadDoctors() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _loadFromAssets(); // Загружаем из assets
      loadMore(); // Подгружаем первую порцию
    } catch (e) {
      debugPrint('❗ Ошибка загрузки врачей: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadFromAssets() async {
    final String jsonString = await rootBundle.loadString('assets/json/doctors.json');
    final List<dynamic> jsonData = json.decode(jsonString);
    _allDoctors.clear();
    _allDoctors.addAll(jsonData.map((item) => Doctor.fromJson(item)));
  }

  void loadMore() {
    final nextDoctors = _allDoctors.skip(_currentPage * 5).take(5).toList();
    _displayedDoctors.addAll(nextDoctors);
    _currentPage++;
    notifyListeners();
  }

  void toggleFavorite(int doctorId) {
    final index = _allDoctors.indexWhere((d) => d.id == doctorId);
    if (index != -1) {
      _allDoctors[index].isFavorite = !_allDoctors[index].isFavorite;
      if (_allDoctors[index].isFavorite) {
        _favorites.add(_allDoctors[index]);
      } else {
        _favorites.removeWhere((d) => d.id == doctorId);
      }
      notifyListeners();
      saveFavorites();
    }
  }

  Future<void> saveFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('favorites', json.encode(_favorites.map((d) => d.toJson()).toList()));
  }

  Future<void> addDoctor(Doctor doctor) async {
    final newId = _allDoctors.isEmpty ? 1 : _allDoctors.map((d) => d.id).reduce((a, b) => a > b ? a : b) + 1;
    final newDoctor = doctor.copyWith(id: newId);
    _allDoctors.add(newDoctor);
    notifyListeners();
  }

  Future<void> updateDoctor(int id, Doctor updatedDoctor) async {
    final index = _allDoctors.indexWhere((d) => d.id == id);
    if (index != -1) {
      _allDoctors[index] = updatedDoctor.copyWith(id: id);
      notifyListeners();
    }
  }

  Future<void> deleteDoctor(int id) async {
    _allDoctors.removeWhere((d) => d.id == id);
    _favorites.removeWhere((d) => d.id == id);
    notifyListeners();
  }

  Future<void> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString('favorites');
    if (jsonString != null && jsonString.isNotEmpty) {
      final List<dynamic> jsonData = json.decode(jsonString);
      _favorites.clear();
      _favorites.addAll(jsonData.map((item) => Doctor.fromJson(item)));
      for (var favorite in _favorites) {
        final index = _allDoctors.indexWhere((d) => d.id == favorite.id);
        if (index != -1) {
          _allDoctors[index].isFavorite = true;
        }
      }
      notifyListeners();
    }
  }
}