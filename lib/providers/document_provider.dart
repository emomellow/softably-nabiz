import 'package:flutter/material.dart';
import '../models/medical_document.dart';

class DocumentProvider with ChangeNotifier {
  final List<MedicalDocument> _documents = [];

  List<MedicalDocument> get documents => [..._documents];

  void addDocument(String title, String path, String category) {
    _documents.add(
      MedicalDocument(
        id: DateTime.now().toString(),
        title: title,
        imagePath: path,
        category: category,
        date: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void deleteDocument(String id) {
    _documents.removeWhere((doc) => doc.id == id);
    notifyListeners();
  }
}