import 'package:flutter/material.dart';
import '../models/symptom_entry.dart';

class SymptomProvider with ChangeNotifier {
  final List<SymptomEntry> _entries = [];

  List<SymptomEntry> get entries => [..._entries].reversed.toList();

  void addEntry(String mood, String note, List<String> feelings) {
    _entries.add(SymptomEntry(
      id: DateTime.now().toString(),
      date: DateTime.now(),
      mood: mood,
      note: note,
      feelings: feelings,
    ));
    notifyListeners();
  }
}