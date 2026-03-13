import 'package:pedometer/pedometer.dart';
import 'dart:async';

class PedometerService {
  // Singleton yapısı: Uygulamanın her yerinden aynı servise erişmek için
  static final PedometerService _instance = PedometerService._internal();
  factory PedometerService() => _instance;
  PedometerService._internal();

  // Adım sayar akışını başlatan metod
  Stream<StepCount> get stepCountStream => Pedometer.stepCountStream;

  // Sensör durumu (Yürüyor mu, duruyor mu?) akışı
  Stream<PedestrianStatus> get pedestrianStatusStream => Pedometer.pedestrianStatusStream;

  // Kalori hesaplama gibi yardımcı bir fonksiyon (Softably Nabız Özel)
  double calculateCalories(int steps) {
    // Ortalama bir değer: 1 adım ~ 0.04 kcal
    return steps * 0.04;
  }

  // Mesafe hesaplama: 1 adım ~ 0.75 metre
  double calculateDistance(int steps) {
    return (steps * 0.75) / 1000; // Kilometre cinsinden
  }
}