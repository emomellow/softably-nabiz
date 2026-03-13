import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class WaterProvider with ChangeNotifier {
  int _glassCount = 0;
  final int _dailyGoal = 8; // Günlük hedef 8 bardak

  int get glassCount => _glassCount;
  int get dailyGoal => _dailyGoal;
  double get progress => _glassCount / _dailyGoal;

  WaterProvider() {
    _loadData();
  }

  // Veriyi kaydet/oku (Her gün sıfırlanması için tarih kontrolü eklenebilir)
  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    _glassCount = prefs.getInt('water_count') ?? 0;
    notifyListeners();
  }

  Future<void> addGlass() async {
    if (_glassCount < 20) { // Mantıklı bir sınır
      _glassCount++;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('water_count', _glassCount);
      notifyListeners();
    }
  }

  Future<void> resetWater() async {
    _glassCount = 0;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('water_count', 0);
    notifyListeners();
  }
}