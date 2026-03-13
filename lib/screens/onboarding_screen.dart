import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:permission_handler/permission_handler.dart';
import '../main.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // İzin durumlarını takip eden değişkenler
  bool _isNotifyGranted = false;
  bool _isContactsGranted = false;
  bool _isCameraGranted = false;
  bool _isActivityGranted = false; // Hata veren değişken buydu, artık tanımlı.

  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }

  // Mevcut izin durumlarını kontrol et
  Future<void> _checkPermissions() async {
    _isNotifyGranted = await Permission.notification.isGranted;
    _isContactsGranted = await Permission.contacts.isGranted;
    _isCameraGranted = await Permission.camera.isGranted;
    setState(() {});
  }

  final List<Map<String, dynamic>> _onboardingData = [
    {
      "title": "İlaçlarını Unutma",
      "subtitle": "Kişiselleştirilmiş hatırlatıcılar ile ilaç saatlerini asla kaçırma, sağlığını şansa bırakma.",
      "icon": Icons.medication_rounded,
      "color": const Color(0xFF0056b3),
      "permissionType": "notification",
      "permDesc": "İlaç saatlerinde seni uyarmamız için bildirim izni gerekiyor.",
    },
    {
      "title": "Hareket ve Spor Takibi",
      "subtitle": "Günlük adım sayını takip et, yaktığın kaloriyi hesapla ve aktif bir yaşama adım at.",
      "icon": Icons.directions_run_rounded,
      "color": Colors.orange.shade800,
      "permissionType": "activity",
      "permDesc": "Adımlarını otomatik sayabilmemiz için hareket sensörü izni gerekiyor.",
    },
    {
      "title": "Tıbbi Belge Kasası",
      "subtitle": "Tahlil, reçete ve raporlarını fotoğraflayarak güvenle sakla, her an elinin altında olsun.",
      "icon": Icons.folder_shared_rounded,
      "color": Colors.purple,
      "permissionType": "camera",
      "permDesc": "Belgeleri fotoğraflayabilmen için kamera izni gerekiyor.",
    },
    {
      "title": "Acil Durum Güvencesi",
      "subtitle": "Kritik durumda acil durum kişilerine tek dokunuşla ulaşılmasını sağla.",
      "icon": Icons.emergency_share_rounded,
      "color": const Color(0xFFD32F2F),
      "permissionType": "contacts",
      "permDesc": "Rehberinden acil durum kişisi seçebilmen için izin gerekiyor.",
    },
    {
      "title": "Su Tüketimini Takip Et",
      "subtitle": "Günlük su hedefini belirle ve sağlığın için yeterli miktarda su içtiğinden emin ol.",
      "icon": Icons.water_drop_rounded,
      "color": Colors.blue,
      "permissionType": "none", // Bu sayfa için özel bir izin gerekmiyor
      "permDesc": "Sağlıklı bir yaşam için hidrasyon çok önemlidir.",
    },
  ];

  Future<void> _requestPermission(String type) async {
    if (type == "none") return;

    PermissionStatus status;
    switch (type) {
      case "notification":
        status = await Permission.notification.request();
        setState(() => _isNotifyGranted = status.isGranted);
        break;
      case "contacts":
        status = await Permission.contacts.request();
        setState(() => _isContactsGranted = status.isGranted);
        break;
      case "camera":
        status = await Permission.camera.request();
        setState(() => _isCameraGranted = status.isGranted);
        break;
      case "activity":
        status = await Permission.activityRecognition.request();
        setState(() => _isActivityGranted = status.isGranted);
        break;
    }
  }

  bool _isCurrentPermissionGranted() {
    String type = _onboardingData[_currentPage]["permissionType"];
    switch (type) {
      case "notification": return _isNotifyGranted;
      case "contacts": return _isContactsGranted;
      case "camera": return _isCameraGranted;
      case "activity": return _isActivityGranted;
      case "none": return true;
      default: return false;
    }
  }
  
  void _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('showOnboarding', false);
    if (mounted) {
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) => const MainNavigationScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) => FadeTransition(opacity: animation, child: child),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            onPageChanged: (value) => setState(() => _currentPage = value),
            itemCount: _onboardingData.length,
            itemBuilder: (context, index) => OnboardingContent(
              title: _onboardingData[index]["title"],
              subtitle: _onboardingData[index]["subtitle"],
              icon: _onboardingData[index]["icon"],
              color: _onboardingData[index]["color"],
              permDesc: _onboardingData[index]["permDesc"],
              isGranted: _isCurrentPermissionGranted(),
              isNone: _onboardingData[index]["permissionType"] == "none",
              onPermissionTap: () => _requestPermission(_onboardingData[index]["permissionType"]),
            ),
          ),
          Positioned(
            bottom: 40,
            left: 30,
            right: 30,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(_onboardingData.length, (index) => _buildDot(index)),
                ),
                const SizedBox(height: 30),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: ElevatedButton(
                    key: ValueKey<int>(_currentPage),
                    onPressed: () {
                      if (_currentPage == _onboardingData.length - 1) {
                        _completeOnboarding();
                      } else {
                        _pageController.nextPage(duration: const Duration(milliseconds: 600), curve: Curves.easeInOutCubic);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _onboardingData[_currentPage]["color"],
                      minimumSize: const Size(double.infinity, 60),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      elevation: 5,
                    ),
                    child: Text(
                      _currentPage == _onboardingData.length - 1 ? "Hadi Başlayalım" : "Devam Et",
                      style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDot(int index) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(right: 8),
      height: 8,
      width: _currentPage == index ? 24 : 8,
      decoration: BoxDecoration(
        color: _currentPage == index ? _onboardingData[_currentPage]["color"] : const Color(0xFFD8D8D8),
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}

class OnboardingContent extends StatelessWidget {
  final String title, subtitle, permDesc;
  final IconData icon;
  final Color color;
  final bool isGranted;
  final bool isNone;
  final VoidCallback onPermissionTap;

  const OnboardingContent({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.permDesc,
    required this.isGranted,
    required this.isNone,
    required this.onPermissionTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(40.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 100, color: color),
          const SizedBox(height: 30),
          Text(title, textAlign: TextAlign.center, style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 15),
          Text(subtitle, textAlign: TextAlign.center, style: TextStyle(fontSize: 15, color: Colors.grey.shade600)),
          const SizedBox(height: 40),
          
          // İZİN KARTI (Eğer sayfa izin gerektiriyorsa gösterilir)
          if (!isNone)
            GestureDetector(
              onTap: isGranted ? null : onPermissionTap,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 500),
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: isGranted ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: isGranted ? Colors.green : Colors.red.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 400),
                      child: isGranted 
                        ? const Icon(Icons.check_circle, color: Colors.green, key: ValueKey("icon_ok")) 
                        : const Icon(Icons.cancel, color: Colors.red, key: ValueKey("icon_no")),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        isGranted ? "Erişim İzni Verildi" : permDesc,
                        style: TextStyle(
                          fontSize: 13, 
                          fontWeight: isGranted ? FontWeight.bold : FontWeight.normal,
                          color: isGranted ? Colors.green.shade700 : Colors.black87
                        ),
                      ),
                    ),
                    if (!isGranted)
                      const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.red),
                  ],
                ),
              ),
            )
          else
            // İzin gerektirmeyen sayfa için bilgilendirme kutusu
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: color.withOpacity(0.05),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: color.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: color),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      permDesc,
                      style: const TextStyle(fontSize: 13, color: Colors.black87),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 100),
        ],
      ),
    );
  }
}