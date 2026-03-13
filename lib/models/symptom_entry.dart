class SymptomEntry {
  final String id;
  final DateTime date;
  final String mood; // "Çok İyi", "İyi", "Orta", "Kötü", "Çok Kötü"
  final String note;
  final List<String> feelings; // "Ağrı", "Yorgunluk", "Mide Bulantısı" vb.

  SymptomEntry({
    required this.id,
    required this.date,
    required this.mood,
    required this.note,
    this.feelings = const [],
  });
}