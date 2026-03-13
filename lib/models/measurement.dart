class Measurement {
  final String id;
  final String type; // 'Tansiyon', 'Şeker', 'Nabız'
  final String value; // Örn: "12/8" veya "95"
  final DateTime date;
  final String? note;

  Measurement({
    required this.id,
    required this.type,
    required this.value,
    required this.date,
    this.note,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type,
      'value': value,
      'date': date.toIso8601String(),
      'note': note,
    };
  }

  factory Measurement.fromMap(Map<String, dynamic> map) {
    return Measurement(
      id: map['id'],
      type: map['type'],
      value: map['value'],
      date: DateTime.parse(map['date']),
      note: map['note'],
    );
  }
}