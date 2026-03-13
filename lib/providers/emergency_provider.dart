import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class EmergencyProvider with ChangeNotifier {
  String _bloodType = "-";
  String _allergies = "Yok";
  String _chronicDiseases = "Yok";
  String _emergencyContactName = "Belirlenmedi";
  String _emergencyContactPhone = "";

  // Getter'lar
  String get bloodType => _bloodType;
  String get allergies => _allergies;
  String get chronicDiseases => _chronicDiseases;
  String get contactName => _emergencyContactName;
  String get contactPhone => _emergencyContactPhone;

  EmergencyProvider() {
    _loadData();
  }

  // --- VERİ YÜKLEME ---
  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    _bloodType = prefs.getString('blood_type') ?? "-";
    _allergies = prefs.getString('allergies') ?? "Yok";
    _chronicDiseases = prefs.getString('chronic') ?? "Yok";
    _emergencyContactName = prefs.getString('e_name') ?? "Belirlenmedi";
    _emergencyContactPhone = prefs.getString('e_phone') ?? "";
    notifyListeners();
  }

  // --- VERİ GÜNCELLEME (REHBER DESTEKLİ) ---
  Future<void> updateEmergencyInfo({
    required String blood,
    required String allergy,
    required String chronic,
    required String name,
    required String phone,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    
    _bloodType = blood;
    _allergies = allergy;
    _chronicDiseases = chronic;
    _emergencyContactName = name.isEmpty ? "Belirlenmedi" : name;
    _emergencyContactPhone = phone.replaceAll(' ', ''); // Boşlukları temizle

    await prefs.setString('blood_type', _bloodType);
    await prefs.setString('allergies', _allergies);
    await prefs.setString('chronic', _chronicDiseases);
    await prefs.setString('e_name', _emergencyContactName);
    await prefs.setString('e_phone', _emergencyContactPhone);
    
    notifyListeners();
  }

  // --- ACİL DURUM MESAJI OLUŞTURUCU ---
  // Bu fonksiyon, SOS butonuna basıldığında gönderilecek metni hazırlar
  String generateEmergencySmsText({
    required String userName,
    required double bmi,
    required double weight,
    required double height,
  }) {
    return """
🚨 SOFTABLY NABIZ: ACİL DURUM! 🚨
Bu bir sağlık yardım çağrısıdır.

👤 Hasta: $userName
🩸 Kan Grubu: $_bloodType
⚠️ Alerjiler: $_allergies
🏥 Kronik: $_chronicDiseases
📏 Boy/Kilo: ${height.toInt()}cm / ${weight.toInt()}kg
⚖️ BMI: ${bmi.toStringAsFixed(1)}

Lütfen bu bilgileri sağlık ekiplerine iletin!
""";
  }
}