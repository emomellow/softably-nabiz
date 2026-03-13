import 'package:share_plus/share_plus.dart';
import '../providers/profile_provider.dart';
import '../providers/emergency_provider.dart';

class EmergencyMessenger {
  static Future<void> sendEmergencyAlert({
    required ProfileProvider profile,
    required EmergencyProvider emergency,
  }) async {
    // Mesaj içeriğini hazırlıyoruz
    String message = """
🚨 ACİL DURUM BİLDİRİMİ! 🚨
Softably Nabız üzerinden gönderildi.

👤 Hasta: ${profile.name}
🩸 Kan Grubu: ${emergency.bloodType}
📏 Boy/Kilo: ${profile.height}cm / ${profile.weight}kg
⚖️ BMI: ${profile.bmi.toStringAsFixed(1)}
⚠️ Alerjiler: ${emergency.allergies}
🏥 Kronik Hastalıklar: ${emergency.chronicDiseases}

Lütfen acil müdahale için bu bilgileri sağlık ekiplerine iletin!
""";

    // Paylaşım veya SMS ekranını açar
    await Share.share(message, subject: 'Acil Sağlık Durumu!');
  }
}