import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/symptom_provider.dart';

class SymptomEntryScreen extends StatefulWidget {
  const SymptomEntryScreen({super.key});

  @override
  State<SymptomEntryScreen> createState() => _SymptomEntryScreenState();
}

class _SymptomEntryScreenState extends State<SymptomEntryScreen> {
  String selectedMood = "İyi";
  final TextEditingController _noteController = TextEditingController();

  final List<Map<String, dynamic>> moods = [
    {"label": "Harika", "emoji": "🤩", "color": Colors.green},
    {"label": "İyi", "emoji": "🙂", "color": Colors.lightGreen},
    {"label": "Orta", "emoji": "😐", "color": Colors.amber},
    {"label": "Kötü", "emoji": "🙁", "color": Colors.orange},
    {"label": "Çok Kötü", "emoji": "😫", "color": Colors.red},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      appBar: AppBar(
        title: const Text("Günlük Durum"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Bugün Nasıl Hissediyorsun?",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            
            // Emoji Seçim Alanı (Hatalar giderildi)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  )
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: moods.map((m) {
                  bool isSelected = selectedMood == m['label'];
                  return GestureDetector(
                    onTap: () => setState(() => selectedMood = m['label']),
                    child: Column(
                      children: [
                        // HATA ÇÖZÜMÜ: TextStyle yerine Opacity Widget kullanıldı
                        Opacity(
                          opacity: isSelected ? 1.0 : 0.3,
                          child: Text(
                            m['emoji'],
                            style: const TextStyle(fontSize: 40),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          m['label'],
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            color: isSelected ? const Color(0xFF0056b3) : Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
            
            const SizedBox(height: 30),
            const Text(
              "Notların (Opsiyonel)",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _noteController,
              maxLines: 4,
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                hintText: "Varsa ağrı, yorgunluk veya yan etkileri not et...",
                hintStyle: const TextStyle(fontSize: 14, color: Colors.grey),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.all(16),
              ),
            ),
            const SizedBox(height: 40),
            
            ElevatedButton(
              onPressed: () {
                Provider.of<SymptomProvider>(context, listen: false)
                    .addEntry(selectedMood, _noteController.text, []);
                
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Günlüğün başarıyla kaydedildi!")),
                );
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 60),
                backgroundColor: const Color(0xFF0056b3),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                elevation: 0,
              ),
              child: const Text(
                "Günlüğü Kaydet",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            )
          ],
        ),
      ),
    );
  }
}