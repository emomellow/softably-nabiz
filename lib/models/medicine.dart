import 'package:flutter/material.dart';

class Medicine {
  final String id;
  final String name; // İlacın adı
  final String dosage; // Örn: 1 Tablet, 5ml
  final TimeOfDay scheduledTime; // Saat kaçta içilecek?
  final List<String> days; // Haftanın hangi günleri?
  final String instruction; // Örn: Aç Karnına, Tok Karnına
  bool isTaken; // Bugün içildi mi?

  Medicine({
    required this.id,
    required this.name,
    required this.dosage,
    required this.scheduledTime,
    required this.days,
    this.instruction = "Tok Karnına",
    this.isTaken = false,
  });

  // Veritabanı (SharedPrefs veya SQLite) işlemleri için Map'e çevirme
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'dosage': dosage,
      'hour': scheduledTime.hour,
      'minute': scheduledTime.minute,
      'days': days,
      'instruction': instruction,
      'isTaken': isTaken,
    };
  }
}