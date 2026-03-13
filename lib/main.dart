import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

// --- EKRANLAR ---
import 'screens/splash_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/medicine_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/measurement_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/emergency_card_screen.dart';

// --- PROVIDERLAR ---
import 'providers/medicine_provider.dart';
import 'providers/measurement_provider.dart';
import 'providers/profile_provider.dart';
import 'providers/emergency_provider.dart';
import 'providers/water_provider.dart';
import 'providers/document_provider.dart';
import 'providers/symptom_provider.dart';
import 'providers/step_provider.dart'; // Yeni: Adım Sayar Provider

// --- SERVİSLER ---
import 'services/notification_service.dart';

void main() async {
  // Flutter motorunu ve sistem bağlamını başlat
  WidgetsFlutterBinding.ensureInitialized();
  
  // 1. Bildirim Servisini Başlat
  final notificationService = NotificationService();
  await notificationService.init();
  
  // 2. Türkçe dil desteğini (Tarih/Saat) başlat
  await initializeDateFormatting('tr_TR', null); 

  // 3. SharedPreferences üzerinden Onboarding durumunu kontrol et
  final prefs = await SharedPreferences.getInstance();
  final bool showOnboarding = prefs.getBool('showOnboarding') ?? true;
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => MedicineProvider()),
        ChangeNotifierProvider(create: (_) => MeasurementProvider()),
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
        ChangeNotifierProvider(create: (_) => EmergencyProvider()),
        ChangeNotifierProvider(create: (_) => WaterProvider()),
        ChangeNotifierProvider(create: (_) => DocumentProvider()),
        ChangeNotifierProvider(create: (_) => SymptomProvider()),
        // SOFTABLY SPOR MOTORU: Adım sayar verilerini tüm uygulamaya dağıtır
        ChangeNotifierProvider(create: (_) => StepProvider()), 
      ],
      child: SoftablyNabiz(showOnboarding: showOnboarding),
    ),
  );
}

class SoftablyNabiz extends StatelessWidget {
  final bool showOnboarding;
  const SoftablyNabiz({super.key, required this.showOnboarding});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Softably Nabız',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0056b3), 
          primary: const Color(0xFF0056b3),
          secondary: const Color(0xFF42a5f5),
          // Spor teması için yardımcı turuncu tonu
          tertiary: Colors.orange.shade800,
          surface: Colors.white,
        ),
        scaffoldBackgroundColor: const Color(0xFFF4F7FA), 
        textTheme: GoogleFonts.poppinsTextTheme(Theme.of(context).textTheme),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            color: Color(0xFF0056b3),
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
          iconTheme: IconThemeData(color: Color(0xFF0056b3)),
        ),
      ),
      // İlk açılışta Splash Screen, o bittikten sonra InitializerScreen/Onboarding
      home: const SplashScreen(),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const DashboardScreen(),
    const MedicineScreen(),
    const MeasurementScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: (_currentIndex == 0 || _currentIndex == 3)
          ? null 
          : AppBar(
              title: Text(_getAppBarTitle(_currentIndex)),
              actions: [
                IconButton(
                  icon: const Icon(Icons.medical_services_outlined, color: Colors.red),
                  tooltip: "Tıbbi Kimlik",
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const EmergencyCardScreen()),
                    );
                  },
                ),
              ],
            ),
      body: _screens[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08), 
              blurRadius: 15, 
              offset: const Offset(0, -5)
            )
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          type: BottomNavigationBarType.fixed,
          selectedItemColor: const Color(0xFF0056b3),
          unselectedItemColor: Colors.grey[400],
          backgroundColor: Colors.white,
          elevation: 0,
          selectedFontSize: 12,
          unselectedFontSize: 12,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.grid_view_outlined), 
              activeIcon: Icon(Icons.grid_view_rounded),
              label: "Özet"
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.medication_outlined), 
              activeIcon: Icon(Icons.medication),
              label: "İlaçlar"
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.favorite_outline), 
              activeIcon: Icon(Icons.favorite),
              label: "Ölçüm"
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline), 
              activeIcon: Icon(Icons.person),
              label: "Profil"
            ),
          ],
        ),
      ),
    );
  }

  String _getAppBarTitle(int index) {
    switch (index) {
      case 1: return "İlaç Takibi";
      case 2: return "Sağlık Ölçümleri";
      case 3: return "Profilim";
      default: return "Softably Nabız";
    }
  }
}