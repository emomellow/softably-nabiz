import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; 
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart'; 
import '../providers/medicine_provider.dart';
import '../providers/measurement_provider.dart';
import '../providers/profile_provider.dart';
import '../providers/emergency_provider.dart';
import '../providers/water_provider.dart'; 
import '../providers/document_provider.dart';
import '../providers/symptom_provider.dart'; // Semptom sağlayıcısı
import '../providers/step_provider.dart'; // Spor verileri için eklendi
import '../services/pdf_service.dart';
import 'medical_gallery_screen.dart'; 
import 'symptom_entry_screen.dart'; // Semptom giriş ekranı

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Veri sağlayıcılarını dinliyoruz
    final medicineProvider = Provider.of<MedicineProvider>(context);
    final measurementProvider = Provider.of<MeasurementProvider>(context);
    final profileProvider = Provider.of<ProfileProvider>(context);
    final emergencyProvider = Provider.of<EmergencyProvider>(context);
    final waterProvider = Provider.of<WaterProvider>(context);
    final symptomProvider = Provider.of<SymptomProvider>(context);
    final stepProvider = Provider.of<StepProvider>(context); // Yeni spor sağlayıcısı
    
    final medicines = medicineProvider.medicines;
    final measurements = measurementProvider.measurements;
    final recentSymptoms = symptomProvider.entries;

    // İlaç başarı oranı hesaplama
    final takenCount = medicines.where((m) => m.isTaken).length;
    final totalCount = medicines.length;
    final progress = totalCount == 0 ? 0.0 : takenCount / totalCount;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Üst Bölüm: Karşılama, SOS ve PDF Rapor
            _buildHeader(context, takenCount, totalCount, progress, medicines, measurements, profileProvider, emergencyProvider),
            
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- SU TAKİBİ WIDGETI ---
                  const Text(
                    "Su Tüketimi",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  _buildWaterTracker(context, waterProvider),
                  
                  const SizedBox(height: 25),
                  
                  const Text(
                    "Hızlı İşlemler",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 15),
                  
                  // --- HIZLI İŞLEMLER SATIRI ---
                  Row(
                    children: [
                      _buildQuickAction(
                        context, 
                        icon: Icons.favorite, 
                        label: "Nabız", 
                        color: Colors.redAccent,
                        onTap: () => _showSnackBar(context, "Ölçümler sekmesinden nabız ekleyebilirsiniz."),
                      ),
                      const SizedBox(width: 10),
                      _buildQuickAction(
                        context, 
                        icon: Icons.water_drop, 
                        label: "Şeker", 
                        color: Colors.orangeAccent,
                        onTap: () => _showSnackBar(context, "Ölçümler sekmesinden şeker ekleyebilirsiniz."),
                      ),
                      const SizedBox(width: 10),
                      _buildQuickAction(
                        context, 
                        icon: Icons.edit_note_rounded, 
                        label: "Günlük", 
                        color: Colors.teal,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const SymptomEntryScreen()),
                          );
                        },
                      ),
                      const SizedBox(width: 10),
                      _buildQuickAction(
                        context, 
                        icon: Icons.folder_shared_rounded, 
                        label: "Belgeler", 
                        color: Colors.purple,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const MedicalGalleryScreen()),
                          );
                        },
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 30),

                  // --- SON SEMPTOM KAYITLARI (KÜÇÜK LİSTE) ---
                  if (recentSymptoms.isNotEmpty) ...[
                    const Text(
                      "Son Semptom Kayıtları",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 15),
                    ...recentSymptoms.take(2).map((entry) => _buildSymptomMiniCard(entry)).toList(),
                    const SizedBox(height: 30),
                  ],
                  
                  const Text(
                    "Bugünkü İlaç Programın",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 15),
                  
                  medicines.isEmpty 
                    ? _buildEmptyState()
                    : Column(
                        children: medicines.take(4).map((med) => _buildMedicineMiniCard(med)).toList(),
                      ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- ADIM SAYAR WIDGETI (SOFTABLY SPORT) ---
  Widget _buildStepCounter(BuildContext context, StepProvider steps) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15, offset: const Offset(0, 5))],
      ),
      child: Row(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 70,
                height: 70,
                child: CircularProgressIndicator(
                  value: steps.progress,
                  strokeWidth: 8,
                  strokeCap: StrokeCap.round,
                  backgroundColor: Colors.orange.shade50,
                  color: Colors.orange.shade800,
                ),
              ),
              Icon(Icons.directions_run_rounded, color: Colors.orange.shade800),
            ],
          ),
          const SizedBox(width: 25),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "${steps.currentSteps} Adım",
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
                ),
                Text(
                  "Hedef: ${steps.stepGoal} Adım",
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _miniStepInfo(Icons.local_fire_department, "${steps.calories.toStringAsFixed(0)} kcal"),
                    _miniStepInfo(Icons.straighten, "${steps.distance.toStringAsFixed(1)} km"),
                    _miniStepInfo(Icons.speed, steps.status),
                  ],
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniStepInfo(IconData icon, String label) {
    return Row(
      children: [
        Icon(icon, size: 14, color: Colors.orange.shade800),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500)),
      ],
    );
  }

  void _showSnackBar(BuildContext context, String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  // --- SEMPTOM MİNİ KART TASARIMI ---
  Widget _buildSymptomMiniCard(dynamic entry) {
    final Map<String, String> moodEmojis = {
      "Harika": "🤩", "İyi": "🙂", "Orta": "😐", "Kötü": "🙁", "Çok Kötü": "😫"
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Row(
        children: [
          Text(moodEmojis[entry.mood] ?? "🤔", style: const TextStyle(fontSize: 30)),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(entry.mood, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Text(
                  entry.note.isEmpty ? "Not eklenmemiş" : entry.note,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
              ],
            ),
          ),
          Text(
            "${entry.date.day}/${entry.date.month}",
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }

  // --- GELİŞMİŞ SU TAKİBİ TASARIMI ---
  Widget _buildWaterTracker(BuildContext context, WaterProvider water) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15, offset: const Offset(0, 5))
        ],
      ),
      child: Row(
        children: [
          Stack(
            alignment: Alignment.bottomCenter,
            children: [
              Container(
                width: 45,
                height: 65,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.blue.shade100, width: 2.5),
                  borderRadius: const BorderRadius.vertical(bottom: Radius.circular(10), top: Radius.circular(5)),
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 600),
                width: 40,
                height: 60 * (water.progress > 1 ? 1 : water.progress),
                decoration: BoxDecoration(
                  color: Colors.blue.shade400,
                  borderRadius: const BorderRadius.vertical(bottom: Radius.circular(8)),
                ),
              ),
            ],
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Günlük Hedef", style: TextStyle(color: Colors.grey, fontSize: 13)),
                Text(
                  "${water.glassCount} / ${water.dailyGoal} Bardak",
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: water.progress,
                    backgroundColor: Colors.blue.shade50,
                    color: Colors.blue.shade400,
                    minHeight: 6,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 15),
          IconButton.filled(
            onPressed: () {
              HapticFeedback.lightImpact();
              water.addGlass();
            },
            icon: const Icon(Icons.add_rounded),
            style: IconButton.styleFrom(
              backgroundColor: const Color(0xFF0056b3),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            ),
          ),
        ],
      ),
    );
  }

  // --- HEADER TASARIMI ---
  Widget _buildHeader(
    BuildContext context, 
    int taken, 
    int total, 
    double progress, 
    dynamic medicines, 
    dynamic measurements,
    ProfileProvider profile,
    EmergencyProvider emergency,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 50, 20, 30),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0056b3), Color(0xFF42a5f5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Merhaba 👋", style: TextStyle(color: Colors.white, fontSize: 16)),
              Row(
                children: [
                  _buildSosButton(context, profile, emergency),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.picture_as_pdf, color: Colors.white, size: 28),
                    onPressed: () async => await PdfService.generateHealthReport(
                      measurements: measurements,
                      medicines: medicines,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const Text(
            "Softably Nabız",
            style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 25),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 60,
                      height: 60,
                      child: CircularProgressIndicator(
                        value: progress,
                        backgroundColor: Colors.white24,
                        color: Colors.white,
                        strokeWidth: 6,
                      ),
                    ),
                    Text("%${(progress * 100).toInt()}", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("İlaç Başarı Oranı", style: TextStyle(color: Colors.white70, fontSize: 14)),
                      Text(
                        total == 0 ? "Bugün için kayıt yok" : "$total İlaç / $taken İçildi",
                        style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- SOS VE DİĞER YARDIMCI WIDGETLAR ---
  Widget _buildSosButton(BuildContext context, ProfileProvider profile, EmergencyProvider emergency) {
    return GestureDetector(
      onLongPress: () {
        HapticFeedback.heavyImpact();
        final message = emergency.generateEmergencySmsText(
          userName: profile.name, bmi: profile.bmi, weight: profile.weight, height: profile.height,
        );
        Share.share(message, subject: "ACİL DURUM");
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.red.shade600,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.red.withOpacity(0.4), blurRadius: 8, offset: const Offset(0, 3))],
        ),
        child: const Row(
          children: [
            Icon(Icons.sos, color: Colors.white, size: 20),
            SizedBox(width: 4),
            Text("SOS", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickAction(BuildContext context, {required IconData icon, required String label, required Color color, required VoidCallback onTap}) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.grey.shade100),
          ),
          child: Column(
            children: [
              CircleAvatar(backgroundColor: color.withOpacity(0.1), child: Icon(icon, color: color, size: 24)),
              const SizedBox(height: 10),
              Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMedicineMiniCard(dynamic med) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Row(
        children: [
          Icon(Icons.medication_rounded, color: const Color(0xFF0056b3), size: 30),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(med.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Text(med.instruction, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
              ],
            ),
          ),
          Text(
            "${med.scheduledTime.hour.toString().padLeft(2, '0')}:${med.scheduledTime.minute.toString().padLeft(2, '0')}",
            style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0056b3)),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Text("Bugün için planlanmış ilaç bulunmuyor.", style: TextStyle(color: Colors.grey)),
      ),
    );
  }
}