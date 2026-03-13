import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileProvider with ChangeNotifier {
  String _name = "Kullanıcı";
  int _age = 0;
  double _height = 0; // cm
  double _weight = 0; // kg

  String get name => _name;
  int get age => _age;
  double get height => _height;
  double get weight => _weight;

  // Vücut Kitle İndeksi (BMI) Hesaplama
  double get bmi {
    if (_height <= 0 || _weight <= 0) return 0;
    return _weight / ((_height / 100) * (_height / 100));
  }

  ProfileProvider() {
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    _name = prefs.getString('user_name') ?? "Kullanıcı";
    _age = prefs.getInt('user_age') ?? 0;
    _height = prefs.getDouble('user_height') ?? 0;
    _weight = prefs.getDouble('user_weight') ?? 0;
    notifyListeners();
  }

  Future<void> updateProfile(String name, int age, double height, double weight) async {
    final prefs = await SharedPreferences.getInstance();
    _name = name; _age = age; _height = height; _weight = weight;
    
    await prefs.setString('user_name', name);
    await prefs.setInt('user_age', age);
    await prefs.setDouble('user_height', height);
    await prefs.setDouble('user_weight', weight);
    notifyListeners();
  }
}