import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/measurement.dart';
import '../providers/measurement_provider.dart';
import '../widgets/measurement_chart.dart'; // Grafik widget'ını import ettik

class MeasurementScreen extends StatelessWidget {
  const MeasurementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final measurementProvider = Provider.of<MeasurementProvider>(context);
    final history = measurementProvider.measurements;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Grafik Bölümü ---
            if (history.isNotEmpty) ...[
              const Text(
                "Haftalık Analiz",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 15),
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4))
                  ],
                ),
                child: Column(
                  children: [
                    // Varsayılan olarak son girilen türün grafiğini gösterir
                    MeasurementChart(
                      data: history.where((m) => m.type == history.first.type).toList(),
                      color: _getTypeColor(history.first.type),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(
                        "${history.first.type} Trendi",
                        style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                            fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
            ],

            const Text("Neyi Ölçmek İstersin?",
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0056b3))),
            const SizedBox(height: 20),

            // Ölçüm Seçenekleri
            Row(
              children: [
                _buildTypeCard(
                    context, "Tansiyon", Icons.speed, Colors.redAccent, "mmHg"),
                const SizedBox(width: 15),
                _buildTypeCard(
                    context, "Nabız", Icons.favorite, Colors.pinkAccent, "bpm"),
              ],
            ),
            const SizedBox(height: 15),
            Row(
              children: [
                _buildTypeCard(context, "Şeker", Icons.water_drop,
                    Colors.orangeAccent, "mg/dL"),
                const SizedBox(width: 15),
                _buildTypeCard(context, "Kilo", Icons.monitor_weight,
                    Colors.greenAccent, "kg"),
              ],
            ),

            const SizedBox(height: 30),
            const Text("Son Kayıtların",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),

            history.isEmpty
                ? const Center(
                    child: Padding(
                    padding: EdgeInsets.only(top: 20),
                    child: Text("Henüz bir ölçüm kaydı yok."),
                  ))
                : Column(
                    children: history.map((m) => _buildHistoryTile(m)).toList(),
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeCard(BuildContext context, String title, IconData icon,
      Color color, String unit) {
    return Expanded(
      child: InkWell(
        onTap: () => _showAddDialog(context, title, unit),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)
            ],
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 35),
              const SizedBox(height: 10),
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddDialog(BuildContext context, String type, String unit) {
    final controller = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            top: 20,
            left: 20,
            right: 20),
        decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("$type Değeri Girin ($unit)",
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),
            TextField(
              controller: controller,
              keyboardType: TextInputType.text, // "12/8" gibi girişler için text
              decoration: InputDecoration(
                  hintText: "Örn: 12/8 veya 95",
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15))),
            ),
            const SizedBox(height: 15),
            ElevatedButton(
              onPressed: () {
                if (controller.text.isNotEmpty) {
                  final m = Measurement(
                    id: DateTime.now().toString(),
                    type: type,
                    value: controller.text,
                    date: DateTime.now(),
                  );
                  Provider.of<MeasurementProvider>(context, listen: false)
                      .addMeasurement(m);
                  Navigator.pop(context);
                }
              },
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0056b3),
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15))),
              child:
                  const Text("Kaydet", style: TextStyle(color: Colors.white)),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryTile(Measurement m) {
    Color color = _getTypeColor(m.type);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(15)),
      child: Row(
        children: [
          Container(
            width: 5,
            height: 40,
            decoration: BoxDecoration(
                color: color, borderRadius: BorderRadius.circular(10)),
          ),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(m.type, style: const TextStyle(fontWeight: FontWeight.bold)),
              Text(
                "${m.date.day}/${m.date.month} ${m.date.hour}:${m.date.minute.toString().padLeft(2, '0')}",
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              )
            ],
          ),
          const Spacer(),
          Text(m.value,
              style: TextStyle(
                  fontWeight: FontWeight.bold, color: color, fontSize: 16)),
        ],
      ),
    );
  }

  // Tür renklerini merkezi bir yerden yönetmek için yardımcı fonksiyon
  Color _getTypeColor(String type) {
    switch (type) {
      case "Tansiyon":
        return Colors.redAccent;
      case "Nabız":
        return Colors.pinkAccent;
      case "Şeker":
        return Colors.orangeAccent;
      case "Kilo":
        return Colors.greenAccent;
      default:
        return Colors.blueAccent;
    }
  }
}