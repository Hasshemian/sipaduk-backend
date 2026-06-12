import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'language_provider.dart';
import 'intro.dart'; 
import 'auth_page.dart';

class SettingPage extends StatelessWidget {
  const SettingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final lp = Provider.of<LanguageProvider>(context);

    return Padding(
      padding: const EdgeInsets.all(25.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(lp.isEnglish ? "Settings" : "Pengaturan", style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF4A2C2A))),
          const SizedBox(height: 30),
          
          _buildSettingTile(Icons.language, lp.isEnglish ? "Change to Indonesian" : "Ganti ke Bahasa Inggris", () {
            lp.toggleLanguage();
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(lp.isEnglish ? "Language changed to English" : "Bahasa diubah ke Indonesia"), duration: const Duration(seconds: 1)));
          }),
          
          _buildSettingTile(Icons.lock_reset_rounded, lp.isEnglish ? "Change Password" : "Ganti Kata Sandi", () {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const AuthPage(initialPage: 2)));
          }),
          
          const Spacer(),
          
          GestureDetector(
            onTap: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.setBool('isLoggedIn', false);

              if (!context.mounted) return;
              Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (context) => const IntroPage()), (route) => false);
            },
            child: Container(
              width: double.infinity, height: 60,
              decoration: BoxDecoration(color: Colors.redAccent, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.redAccent.withAlpha(80), blurRadius: 10, offset: const Offset(0, 5))]),
              child: Center(child: Text(lp.isEnglish ? "LOGOUT" : "KELUAR", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16))),
            ),
          ),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildSettingTile(IconData icon, String title, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      child: ListTile(
        onTap: onTap, leading: Icon(icon, color: const Color(0xFFFF8C00)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        trailing: const Icon(Icons.chevron_right, size: 20),
        tileColor: Colors.orange[50]!.withAlpha(100),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
    );
  }
}