import 'package:flutter/material.dart';
import 'dart:io'; 
import 'package:image_picker/image_picker.dart'; 
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'language_provider.dart';
import 'cooking_provider.dart';
import 'cooking_setup.dart';
import 'monitoring.dart';
import 'about.dart';
import 'profile.dart';
import 'setting.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});
  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final PageController _pageController = PageController(initialPage: 1);
  int _selectedIndex = 1;
  File? _profileImage;

  // Variabel penampung data user dinamis
  String _currentUsername = "User";
  String _currentEmail = "user@sipaduk.com";

  @override
  void initState() {
    super.initState();
    _loadProfileImage();
    _loadUserData(); 
  }

  // Load data dari SharedPreferences
  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _currentUsername = prefs.getString('username') ?? "User";
      _currentEmail = prefs.getString('email') ?? "user@sipaduk.com";
    });
  }

  Future<void> _loadProfileImage() async {
    final prefs = await SharedPreferences.getInstance();
    final String? imagePath = prefs.getString('profile_path');
    if (imagePath != null && imagePath.isNotEmpty) {
      setState(() => _profileImage = File(imagePath));
    }
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('profile_path', image.path);
      setState(() => _profileImage = File(image.path));
    }
  }

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
    _pageController.animateToPage(index, duration: const Duration(milliseconds: 600), curve: Curves.easeInOutQuart);
  }

  @override
  Widget build(BuildContext context) {
    final lp = Provider.of<LanguageProvider>(context);
    final cp = Provider.of<CookingProvider>(context);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          _buildBackgroundDesign(),
          PageView(
            controller: _pageController,
            onPageChanged: (index) => setState(() => _selectedIndex = index),
            children: [
              const AboutPage(),
              _buildHomeContent(lp, cp),
              ProfilePage(
                profileImage: _profileImage, 
                onPickImage: _pickImage,
                username: _currentUsername,
                email: _currentEmail,
              ),
              const SettingPage(),
            ],
          ),
          _buildBottomNav(),
        ],
      ),
    );
  }

  Widget _buildHomeContent(LanguageProvider lp, CookingProvider cp) {
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(lp),
          const SizedBox(height: 20),
          _buildProjectInfo(lp), // Deskripsi Panjang di sini
          const SizedBox(height: 30),
          _buildMenuActions(lp, cp),
        ],
      ),
    );
  }

  Widget _buildHeader(LanguageProvider lp) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(lp.isEnglish ? "Welcome," : "Selamat Datang,", style: const TextStyle(fontSize: 16, color: Colors.blueGrey)),
              Text(_currentUsername, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFF4A2C2A))),
            ],
          ),
          _buildSmallAvatar(),
        ],
      ),
    );
  }

  Widget _buildSmallAvatar() {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.orange, width: 2)),
      child: CircleAvatar(
        radius: 25, 
        backgroundColor: Colors.orange[100],
        backgroundImage: _profileImage != null ? FileImage(_profileImage!) : null,
        child: _profileImage == null ? const Icon(Icons.person, color: Colors.orange, size: 30) : null,
      ),
    );
  }

  Widget _buildProjectInfo(LanguageProvider lp) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25),
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: Colors.white, 
          borderRadius: BorderRadius.circular(25), 
          boxShadow: [BoxShadow(color: Colors.black.withAlpha(15), blurRadius: 25, offset: const Offset(0, 12))]
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [const Icon(Icons.auto_awesome, color: Color(0xFFFF8C00), size: 18), const SizedBox(width: 10), Text(lp.isEnglish ? "AUTOMATIC STIRRING MACHINE" : "MESIN PENGADUK OTOMATIS", style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFFFF8C00), fontSize: 12, letterSpacing: 1.2))]),
            const SizedBox(height: 15),
            Text(
              lp.isEnglish 
              ? "SIPADUK is an innovative automatic stirring machine technology specifically designed to improve efficiency and consistency in cooking processes. The system works automatically to ensure evenly stirred food, maintaining flavor quality and minimizing risks."
              : "SIPADUK adalah inovasi teknologi mesin pengaduk masakan otomatis yang dirancang khusus untuk meningkatkan efisiensi dan konsistensi dalam proses memasak. Sistem ini bekerja secara otomatis untuk memastikan masakan teraduk rata, menjaga kualitas rasa, dan meminimalisir risiko.",
              style: const TextStyle(fontSize: 13, color: Color(0xFF4A2C2A), height: 1.7), textAlign: TextAlign.justify,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuActions(LanguageProvider lp, CookingProvider cp) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25),
      child: Column(children: [
        _menuCard("Ayo Memulai Memasak", "Atur parameter mesin", Icons.play_arrow_rounded, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const CookingSetupPage()))),
        const SizedBox(height: 18),
        Opacity(
          opacity: cp.isCooking ? 1.0 : 0.5,
          child: _menuCard("Monitoring Mesin", "Pantau status real-time", Icons.speed_rounded, onTap: cp.isCooking ? () => Navigator.push(context, MaterialPageRoute(builder: (context) => const MonitoringPage())) : null),
        ),
      ]),
    );
  }

  Widget _menuCard(String title, String sub, IconData icon, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFFFF8C00), 
          borderRadius: BorderRadius.circular(22),
          boxShadow: [BoxShadow(color: Colors.orange.withAlpha(90), blurRadius: 18, offset: const Offset(0, 10))]
        ),
        child: Row(children: [
          CircleAvatar(backgroundColor: Colors.white, child: Icon(icon, color: const Color(0xFFFF8C00))),
          const SizedBox(width: 15),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), Text(sub, style: const TextStyle(color: Colors.white70, fontSize: 12))])),
          const Icon(Icons.chevron_right, color: Colors.white),
        ]),
      ),
    );
  }

  Widget _buildBottomNav() {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        margin: const EdgeInsets.only(bottom: 25),
        width: MediaQuery.of(context).size.width * 0.9, height: 75,
        decoration: BoxDecoration(
          color: const Color(0xFFFF8C00), 
          borderRadius: BorderRadius.circular(38),
          boxShadow: [BoxShadow(color: Colors.orange.withAlpha(100), blurRadius: 25, offset: const Offset(0, 12))]
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [_navIcon(0, Icons.info_outline_rounded), _navIcon(1, Icons.home_filled), _navIcon(2, Icons.person_outline_rounded), _navIcon(3, Icons.settings_outlined)]),
      ),
    );
  }

  Widget _navIcon(int index, IconData icon) {
    return GestureDetector(onTap: () => _onItemTapped(index), child: Icon(icon, color: _selectedIndex == index ? Colors.white : Colors.white60, size: 30));
  }

  Widget _buildBackgroundDesign() {
    return Stack(children: [
      Positioned(top: -50, left: -50, child: CircleAvatar(radius: 120, backgroundColor: Colors.orange.withOpacity(0.08))),
    ]);
  }
}