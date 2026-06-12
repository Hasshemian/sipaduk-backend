import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Import file pendukung aplikasi Anda
import 'intro.dart';
import 'dashboard.dart';
import 'language_provider.dart';
import 'cooking_provider.dart';

void main() async {
  // Pastikan inisialisasi Flutter sudah siap sebelum memanggil kode async
  WidgetsFlutterBinding.ensureInitialized();

  // Konfigurasi transparansi status bar dan navigasi untuk Poco X7
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarIconBrightness: Brightness.dark,
  ));

  // Mengambil status login dari memori internal (SharedPreferences)
  final prefs = await SharedPreferences.getInstance();
  final bool isLoggedIn = prefs.getBool('isLoggedIn') ?? false;

  runApp(
    // Menggunakan MultiProvider untuk mengaktifkan banyak provider sekaligus
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => LanguageProvider()),
        ChangeNotifierProvider(create: (context) => CookingProvider()),
      ],
      child: MyApp(isLoggedIn: isLoggedIn),
    ),
  );
}

class MyApp extends StatelessWidget {
  final bool isLoggedIn;
  
  const MyApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SIPADUK',
      theme: ThemeData(
        fontFamily: 'Poppins',
        useMaterial3: true,
        // Konfigurasi warna utama aplikasi (Orange)
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFF8C00),
          primary: const Color(0xFFFF8C00),
        ),
      ),
      // Logika Gatekeeper: Jika sudah login langsung ke Dashboard, jika belum ke Intro
      home: isLoggedIn ? const DashboardPage() : const IntroPage(),
    );
  }
}