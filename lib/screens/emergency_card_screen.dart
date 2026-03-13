import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_contacts/flutter_contacts.dart'; // Yeni paket
import 'package:permission_handler/permission_handler.dart';
import '../providers/emergency_provider.dart';
import '../providers/profile_provider.dart';

class EmergencyCardScreen extends StatelessWidget {
  const EmergencyCardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final emergency = Provider.of<EmergencyProvider>(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Tıbbi Kimlik", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
        actions: [
          TextButton(
            onPressed: () => _showEditDialog(context, emergency),
            child: const Text("Düzenle", style: TextStyle(fontWeight: FontWeight.bold)),
          )
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(15),
              color: Colors.red.shade50,
              child: const Text(
                "Bu bilgiler acil bir durumda sağlık görevlileri tarafından görüntülenebilir.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.red, fontSize: 13, fontWeight: FontWeight.w500),
              ),
            ),
            const SizedBox(height: 20),
            _buildBloodTypeCard(emergency.bloodType),
            const SizedBox(height: 10),
            _buildSectionTitle("TIBBİ BİLGİLER"),
            _buildMedicalTile("Alerjiler", emergency.allergies, Icons.warning_amber_rounded),
            _buildMedicalTile("Kronik Hastalıklar", emergency.chronicDiseases, Icons.history_edu_rounded),
            const SizedBox(height: 20),
            _buildSectionTitle("ACİL DURUM KİŞİSİ"),
            _buildContactCard(context, emergency),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildBloodTypeCard(String blood) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.red,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [BoxShadow(color: Colors.red.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text("KAN GRUBU", style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold)),
          Text(blood, style: const TextStyle(color: Colors.white, fontSize: 45, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(25, 20, 20, 10),
      child: Text(title, style: TextStyle(color: Colors.grey.shade600, fontSize: 13, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildMedicalTile(String title, String value, IconData icon) {
    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 25),
          leading: Icon(icon, color: Colors.red.shade400),
          title: Text(title, style: const TextStyle(fontSize: 14, color: Colors.grey)),
          subtitle: Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
        ),
        Divider(height: 1, color: Colors.grey.shade100, indent: 25, endIndent: 25),
      ],
    );
  }

  Widget _buildContactCard(BuildContext context, EmergencyProvider provider) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          const CircleAvatar(radius: 25, backgroundColor: Colors.red, child: Icon(Icons.person, color: Colors.white)),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(provider.contactName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Text(provider.contactPhone, style: const TextStyle(color: Colors.grey)),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _pickContactFromPhone(context, provider),
            icon: const Icon(Icons.contact_phone_rounded, color: Colors.blue),
          ),
        ],
      ),
    );
  }

  // YENİ REHBER SEÇME MANTIĞI
  Future<void> _pickContactFromPhone(BuildContext context, EmergencyProvider provider) async {
    if (await FlutterContacts.requestPermission()) {
      final contact = await FlutterContacts.openExternalPick();
      if (contact != null) {
        // Tam detaylı veriyi çekmek için id üzerinden tekrar okuyoruz
        final fullContact = await FlutterContacts.getContact(contact.id);
        if (fullContact != null && fullContact.phones.isNotEmpty) {
          provider.updateEmergencyInfo(
            blood: provider.bloodType,
            allergy: provider.allergies,
            chronic: provider.chronicDiseases,
            name: fullContact.displayName,
            phone: fullContact.phones.first.number,
          );
        }
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Rehber izni reddedildi.")));
    }
  }

  void _showEditDialog(BuildContext context, EmergencyProvider provider) {
    final allergyController = TextEditingController(text: provider.allergies);
    final chronicController = TextEditingController(text: provider.chronicDiseases);
    String selectedBlood = provider.bloodType;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 20, right: 20, top: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Bilgileri Güncelle", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            DropdownButtonFormField<String>(
              value: selectedBlood != "-" ? selectedBlood : null,
              items: ["A+", "A-", "B+", "B-", "AB+", "AB-", "0+", "0-"]
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (v) => selectedBlood = v!,
              decoration: const InputDecoration(labelText: "Kan Grubu", border: OutlineInputBorder()),
            ),
            const SizedBox(height: 15),
            TextField(controller: allergyController, decoration: const InputDecoration(labelText: "Alerjiler", border: OutlineInputBorder())),
            const SizedBox(height: 15),
            TextField(controller: chronicController, decoration: const InputDecoration(labelText: "Kronik Hastalıklar", border: OutlineInputBorder())),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                provider.updateEmergencyInfo(
                  blood: selectedBlood,
                  allergy: allergyController.text,
                  chronic: chronicController.text,
                  name: provider.contactName,
                  phone: provider.contactPhone,
                );
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red, minimumSize: const Size(double.infinity, 50)),
              child: const Text("KAYDET", style: TextStyle(color: Colors.white)),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}