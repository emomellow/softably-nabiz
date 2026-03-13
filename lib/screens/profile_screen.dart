import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/profile_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = Provider.of<ProfileProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Üst Mavi Dekorasyon ve Profil Resmi
            Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                Container(
                  height: 150,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Color(0xFF0056b3),
                    borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
                  ),
                ),
                // HATA DÜZELTİLDİ: 'Position:' parametresi kaldırıldı, doğrudan Positioned widget'ı eklendi.
                Positioned(
                  bottom: -50,
                  child: CircleAvatar(
                    radius: 60,
                    backgroundColor: Colors.white,
                    child: CircleAvatar(
                      radius: 55,
                      backgroundColor: const Color(0xFFE3F2FD),
                      child: const Icon(Icons.person, size: 60, color: Color(0xFF0056b3)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 60),
            Text(profile.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const Text("Sağlık Takip Üyesi", style: TextStyle(color: Colors.grey, fontSize: 14)),
            const SizedBox(height: 30),

            // BMI (Vücut Kitle İndeksi) Kartı
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _buildBmiCard(profile),
            ),

            const SizedBox(height: 25),
            
            // Kullanıcı Bilgileri Listesi
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  _buildProfileTile(Icons.cake_rounded, "Yaş", "${profile.age}"),
                  _buildProfileTile(Icons.height_rounded, "Boy", "${profile.height} cm"),
                  _buildProfileTile(Icons.monitor_weight_rounded, "Kilo", "${profile.weight} kg"),
                ],
              ),
            ),
            
            const SizedBox(height: 30),
            
            // Güncelleme Butonu
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: ElevatedButton.icon(
                onPressed: () => _showEditProfileSheet(context, profile),
                icon: const Icon(Icons.edit_note_rounded, color: Colors.white),
                label: const Text("Bilgilerimi Güncelle", style: TextStyle(color: Colors.white, fontSize: 16)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0056b3),
                  minimumSize: const Size(double.infinity, 55),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  elevation: 2,
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // --- BMI Widget'ı ---
  Widget _buildBmiCard(ProfileProvider profile) {
    String status = "Veri Yok";
    Color color = Colors.grey;
    
    if (profile.bmi > 0) {
      if (profile.bmi < 18.5) { status = "Zayıf"; color = Colors.orange; }
      else if (profile.bmi < 25) { status = "Normal"; color = Colors.green; }
      else if (profile.bmi < 30) { status = "Fazla Kilolu"; color = Colors.orange; }
      else { status = "Obez"; color = Colors.red; }
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15)],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Vücut Kitle İndeksi (BMI)", style: TextStyle(color: Colors.grey, fontSize: 12)),
              const SizedBox(height: 5),
              Text(
                profile.bmi == 0 ? "--" : profile.bmi.toStringAsFixed(1),
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF0056b3)),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
            child: Text(status, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  // --- Profil Bilgi Satırı ---
  Widget _buildProfileTile(IconData icon, String title, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: const Color(0xFFF0F4F8), borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: const Color(0xFF0056b3), size: 22),
        ),
        title: Text(title, style: const TextStyle(fontSize: 14, color: Colors.grey)),
        trailing: Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      ),
    );
  }

  // --- PROFİL GÜNCELLEME FORMU (BOTTOM SHEET) ---
  void _showEditProfileSheet(BuildContext context, ProfileProvider profile) {
    final nameController = TextEditingController(text: profile.name);
    final ageController = TextEditingController(text: profile.age == 0 ? "" : profile.age.toString());
    final heightController = TextEditingController(text: profile.height == 0 ? "" : profile.height.toString());
    final weightController = TextEditingController(text: profile.weight == 0 ? "" : profile.weight.toString());

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          top: 20, left: 20, right: 20,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10))),
              const SizedBox(height: 20),
              const Text("Bilgilerimi Güncelle", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF0056b3))),
              const SizedBox(height: 25),
              
              TextField(
                controller: nameController,
                decoration: InputDecoration(labelText: "Ad Soyad", prefixIcon: const Icon(Icons.person_outline), border: OutlineInputBorder(borderRadius: BorderRadius.circular(15))),
              ),
              const SizedBox(height: 15),
              
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: ageController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(labelText: "Yaş", prefixIcon: const Icon(Icons.cake_outlined), border: OutlineInputBorder(borderRadius: BorderRadius.circular(15))),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: heightController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(labelText: "Boy (cm)", prefixIcon: const Icon(Icons.height), border: OutlineInputBorder(borderRadius: BorderRadius.circular(15))),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              
              TextField(
                controller: weightController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: "Kilo (kg)", prefixIcon: const Icon(Icons.monitor_weight_outlined), border: OutlineInputBorder(borderRadius: BorderRadius.circular(15))),
              ),
              const SizedBox(height: 25),
              
              ElevatedButton(
                onPressed: () {
                  profile.updateProfile(
                    nameController.text,
                    int.tryParse(ageController.text) ?? 0,
                    double.tryParse(heightController.text) ?? 0,
                    double.tryParse(weightController.text) ?? 0,
                  );
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0056b3),
                  minimumSize: const Size(double.infinity, 55),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: const Text("Değişiklikleri Kaydet", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}