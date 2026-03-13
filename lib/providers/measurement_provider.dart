import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/measurement.dart';

class MeasurementProvider with ChangeNotifier {
  List<Measurement> _measurements = [];
  final String _storageKey = 'softably_measurements';

  List<Measurement> get measurements => _measurements;

  MeasurementProvider() {
    loadMeasurements();
  }

  Future<void> saveMeasurements() async {
    final prefs = await SharedPreferences.getInstance();
    final encodedData = json.encode(_measurements.map((m) => m.toMap()).toList());
    await prefs.setString(_storageKey, encodedData);
  }

  Future<void> loadMeasurements() async {
    final prefs = await SharedPreferences.getInstance();
    final savedData = prefs.getString(_storageKey);
    if (savedData != null) {
      final List<dynamic> decodedData = json.decode(savedData);
      _measurements = decodedData.map((item) => Measurement.fromMap(item)).toList();
      notifyListeners();
    }
  }

  void addMeasurement(Measurement measurement) {
    _measurements.insert(0, measurement); // En yeni ölçüm en üstte görünsün
    saveMeasurements();
    notifyListeners();
  }
}