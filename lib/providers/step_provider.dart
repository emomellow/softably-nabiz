import 'package:flutter/material.dart';
import 'package:pedometer/pedometer.dart';
import '../services/pedometer_service.dart';
import 'dart:async';

class StepProvider with ChangeNotifier {
  final PedometerService _pedometerService = PedometerService();
  
  int _currentSteps = 0;
  int _stepGoal = 10000; // Varsayılan günlük hedef
  String _status = 'Duruş'; // Kullanıcının hareket durumu (Yürüyor/Duruyor)
  
  StreamSubscription<StepCount>? _stepCountSubscription;
  StreamSubscription<PedestrianStatus>? _statusSubscription;

  // --- GETTERS ---
  int get currentSteps => _currentSteps;
  int get stepGoal => _stepGoal;
  String get status => _status;
  double get progress => (_currentSteps / _stepGoal).clamp(0.0, 1.0);
  
  // Servisten gelen matematiksel hesaplamalar
  double get calories => _pedometerService.calculateCalories(_currentSteps);
  double get distance => _pedometerService.calculateDistance(_currentSteps);

  StepProvider() {
    _startListening();
  }

  // --- SENSÖR DİNLEME ---
  void _startListening() {
    // Adım Sayısı Akışı
    _stepCountSubscription = _pedometerService.stepCountStream.listen(
      (StepCount event) {
        _currentSteps = event.steps;
        notifyListeners(); // Arayüze "Adım atıldı, güncellen!" komutu gider
      },
      onError: (error) => print("Adım Sayar Hatası: $error"),
    );

    // Hareket Durumu Akışı (Yürüyor mu?)
    _statusSubscription = _pedometerService.pedestrianStatusStream.listen(
      (PedestrianStatus event) {
        _status = (event.status == 'walking') ? 'Yürüyüş' : 'Duruş';
        notifyListeners();
      },
      onError: (error) => print("Durum Sensörü Hatası: $error"),
    );
  }

  // --- METODLAR ---
  void setStepGoal(int newGoal) {
    _stepGoal = newGoal;
    notifyListeners();
  }

  // Uygulama kapandığında dinlemeyi durdur (Batarya dostu)
  @override
  void dispose() {
    _stepCountSubscription?.cancel();
    _statusSubscription?.cancel();
    super.dispose();
  }
}