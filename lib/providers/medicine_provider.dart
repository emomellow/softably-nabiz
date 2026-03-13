import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/medicine.dart';
import '../services/notification_service.dart';

class MedicineProvider with ChangeNotifier {
  List<Medicine> _medicines = [];
  final String _storageKey = 'softably_nabiz_medicines';

  List<Medicine> get medicines => _medicines;

  MedicineProvider() {
    loadMedicines(); // Uygulama başladığında verileri yükle
  }

  // --- VERİ SAKLAMA (SHARED PREFERENCES) ---
  
  Future<void> saveMedicines() async {
    final prefs = await SharedPreferences.getInstance();
    final String encodedData = json.encode(
      _medicines.map((m) => {
        'id': m.id,
        'name': m.name,
        'dosage': m.dosage,
        'hour': m.scheduledTime.hour,
        'minute': m.scheduledTime.minute,
        'days': m.days,
        'instruction': m.instruction,
        'isTaken': m.isTaken,
      }).toList(),
    );
    await prefs.setString(_storageKey, encodedData);
  }

  Future<void> loadMedicines() async {
    final prefs = await SharedPreferences.getInstance();
    final String? savedData = prefs.getString(_storageKey);

    if (savedData != null) {
      final List<dynamic> decodedData = json.decode(savedData);
      _medicines = decodedData.map((item) => Medicine(
        id: item['id'],
        name: item['name'],
        dosage: item['dosage'],
        scheduledTime: TimeOfDay(hour: item['hour'], minute: item['minute']),
        days: List<String>.from(item['days']),
        instruction: item['instruction'],
        isTaken: item['isTaken'],
      )).toList();
      notifyListeners();
    }
  }

  // --- TEMEL İŞLEMLER ---

  void addMedicine(Medicine medicine) {
    _medicines.add(medicine);
    saveMedicines(); // Hafızaya kaydet
    
    // Bildirimi Planla (İlaç ID'sinin hashCode'u benzersiz bir int ID sağlar)
    NotificationService().scheduleMedicineNotification(
      id: medicine.id.hashCode,
      title: "💊 İlaç Vakti: ${medicine.name}",
      body: "${medicine.dosage} vakti geldi. (${medicine.instruction})",
      scheduledTime: medicine.scheduledTime,
    );
    
    notifyListeners();
  }

  void toggleTaken(String id) {
    final index = _medicines.indexWhere((m) => m.id == id);
    if (index != -1) {
      _medicines[index].isTaken = !_medicines[index].isTaken;
      saveMedicines();
      notifyListeners();
    }
  }

  void deleteMedicine(String id) {
    // Önce o ilaca ait bildirimi iptal et
    NotificationService().plugin.cancel(id.hashCode);
    
    _medicines.removeWhere((m) => m.id == id);
    saveMedicines();
    notifyListeners();
  }
}