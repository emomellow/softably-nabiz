class MedicalDocument {
  final String id;
  final String title;
  final String imagePath;
  final String category; // Reçete, Tahlil, Rapor
  final DateTime date;

  MedicalDocument({
    required this.id,
    required this.title,
    required this.imagePath,
    required this.category,
    required this.date,
  });
}