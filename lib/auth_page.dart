import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'language_provider.dart';
import 'dashboard.dart';

class AuthPage extends StatefulWidget {
  final int initialPage;
  const AuthPage({super.key, this.initialPage = 0});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  late int currentPage;
  bool _isLoading = false;

  // KONFIGURASI API - Gunakan IP Laptop Anda
  final String baseUrl = "http://192.168.137.1/sipaduk/auth.php";

  final TextEditingController _userController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    currentPage = widget.initialPage;
  }

  void _changePage(int pageIndex) {
    _userController.clear();
    _emailController.clear();
    _passwordController.clear();
    setState(() => currentPage = pageIndex);
  }

  // --- LOGIKA LOGIN ---
  Future<void> _handleLogin() async {
    if (_userController.text.isEmpty || _passwordController.text.isEmpty) {
      _showSnackBar("Harap isi semua kolom!", Colors.red);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        body: {
          'type': 'login',
          'username': _userController.text,
          'password': _passwordController.text,
        },
      );

      final data = jsonDecode(response.body);

      if (data['status'] == 'success') {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('isLoggedIn', true);
        await prefs.setString('username', data['user']['username']);
        await prefs.setString('email', data['user']['email'] ?? "user@sipaduk.com");

        if (!mounted) return;
        Navigator.pushReplacement(
          context, 
          MaterialPageRoute(builder: (context) => const DashboardPage())
        );
      } else {
        _showSnackBar(data['message'], Colors.red);
      }
    } catch (e) {
      _showSnackBar("Koneksi gagal! Cek XAMPP & IP.", Colors.red);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // --- LOGIKA REGISTER ---
  Future<void> _handleRegister() async {
    if (_userController.text.isEmpty || _emailController.text.isEmpty || _passwordController.text.isEmpty) {
      _showSnackBar("Harap lengkapi semua kolom!", Colors.red);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        body: {
          'type': 'register',
          'username': _userController.text,
          'email': _emailController.text,
          'password': _passwordController.text,
        },
      );

      final data = jsonDecode(response.body);

      if (data['status'] == 'success') {
        _showSnackBar("Akun berhasil dibuat! Silakan Login", Colors.green);
        _changePage(0);
      } else {
        _showSnackBar(data['message'], Colors.red);
      }
    } catch (e) {
      _showSnackBar("Gagal mendaftar! Cek server.", Colors.red);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showSnackBar(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color, behavior: SnackBarBehavior.floating)
    );
  }

  @override
  Widget build(BuildContext context) {
    final lp = Provider.of<LanguageProvider>(context);
    return Scaffold(
      backgroundColor: const Color(0xFFFF8C00),
      body: Stack(
        children: [
          _buildBackgroundBubbles(),
          Align(
            alignment: Alignment.bottomCenter,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 600),
              child: _buildCurrentCard(lp),
            ),
          ),
          if (_isLoading) 
            Container(
              color: Colors.black26,
              child: const Center(child: CircularProgressIndicator(color: Colors.white)),
            ),
        ],
      ),
    );
  }

  Widget _buildCurrentCard(LanguageProvider lp) {
    if (currentPage == 0) return _buildLoginCard(lp);
    if (currentPage == 1) return _buildRegisterCard(lp);
    return _buildForgotPasswordCard(lp);
  }

  Widget _buildLoginCard(LanguageProvider lp) {
    return _baseCard(
      key: 0,
      title: lp.isEnglish ? "Welcome!" : "Selamat Datang!",
      subtitle: lp.isEnglish ? "Please login to continue" : "Silakan masuk untuk melanjutkan",
      content: [
        _buildClayInput(lp.isEnglish ? "USERNAME" : "NAMA PENGGUNA", "shemi123", _userController, false),
        const SizedBox(height: 20),
        _buildClayInput(lp.isEnglish ? "PASSWORD" : "KATA SANDI", "••••••••", _passwordController, true),
        const SizedBox(height: 30),
        _buildMainButton(lp.isEnglish ? "LOGIN NOW" : "MASUK SEKARANG", _handleLogin),
        const SizedBox(height: 25),
        _buildSwitchText(
          lp.isEnglish ? "Don't have an account? " : "Belum memiliki akun? ", 
          lp.isEnglish ? "Register" : "Daftar", 
          () => _changePage(1)
        ),
      ],
    );
  }

  Widget _buildRegisterCard(LanguageProvider lp) {
    return _baseCard(
      key: 1,
      title: lp.isEnglish ? "Create Account" : "Buat Akun",
      subtitle: lp.isEnglish ? "Register for SIPADUK app" : "Daftar gratis untuk aplikasi SIPADUK",
      content: [
        _buildClayInput(lp.isEnglish ? "USERNAME" : "USERNAME", "shemi_poker", _userController, false),
        const SizedBox(height: 15),
        _buildClayInput(lp.isEnglish ? "EMAIL ADDRESS" : "ALAMAT EMAIL", "email@sipaduk.com", _emailController, false),
        const SizedBox(height: 15),
        _buildClayInput(lp.isEnglish ? "PASSWORD" : "KATA SANDI", "••••••••", _passwordController, true),
        const SizedBox(height: 30),
        _buildMainButton(lp.isEnglish ? "REGISTER NOW" : "DAFTAR SEKARANG", _handleRegister),
        const SizedBox(height: 25),
        _buildSwitchText(
          lp.isEnglish ? "Already have an account? " : "Sudah memiliki akun? ", 
          lp.isEnglish ? "Login" : "Masuk", 
          () => _changePage(0)
        ),
      ],
    );
  }

  Widget _buildForgotPasswordCard(LanguageProvider lp) {
    return _baseCard(
      key: 2,
      title: lp.isEnglish ? "Reset Password" : "Atur Ulang Sandi",
      subtitle: lp.isEnglish ? "Enter your email" : "Masukkan email Anda",
      content: [
        const SizedBox(height: 20),
        _buildClayInput(lp.isEnglish ? "EMAIL ADDRESS" : "ALAMAT EMAIL", "admin@sipaduk.com", _emailController, false),
        const SizedBox(height: 40),
        _buildMainButton(lp.isEnglish ? "SEND INSTRUCTIONS" : "KIRIM INSTRUKSI", () {}),
        const SizedBox(height: 35),
        _buildSwitchText(lp.isEnglish ? "Remember password? " : "Ingat kata sandi? ", "Kembali Masuk", () => _changePage(0)),
      ],
    );
  }

  Widget _baseCard({required int key, required String title, required String subtitle, required List<Widget> content}) {
    return Container(
      key: ValueKey(key),
      height: MediaQuery.of(context).size.height * 0.8,
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Colors.white, 
        borderRadius: BorderRadius.only(topLeft: Radius.circular(45), topRight: Radius.circular(45))
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 35, vertical: 40), 
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Color(0xFF4A2C2A))), 
          Text(subtitle, style: const TextStyle(color: Colors.blueGrey, fontSize: 15)), 
          const SizedBox(height: 30), 
          ...content
        ])
      ),
    );
  }

  Widget _buildClayInput(String label, String hint, TextEditingController ctrl, bool isPass) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start, 
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF4A2C2A), fontSize: 11, letterSpacing: 1.2)), 
        const SizedBox(height: 10), 
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFFFFBF8), 
            borderRadius: BorderRadius.circular(15), 
            boxShadow: [BoxShadow(color: Colors.orange.withAlpha(20), offset: const Offset(5, 5), blurRadius: 10)]
          ), 
          child: TextField(
            controller: ctrl, 
            obscureText: isPass, 
            // PERBAIKAN: Menambahkan gaya teks saat mengetik
            style: const TextStyle(
              color: Color(0xFF4A2C2A), 
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
            decoration: InputDecoration(
              hintText: hint, 
              hintStyle: const TextStyle(color: Colors.grey, fontSize: 14, fontWeight: FontWeight.normal),
              border: InputBorder.none, 
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18)
            )
          )
        )
      ]
    );
  }

  Widget _buildMainButton(String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap, 
      child: Container(
        width: double.infinity, height: 60, 
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20), 
          gradient: const LinearGradient(colors: [Color(0xFFFFAD42), Color(0xFFFF8C00)]),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFF8C00).withAlpha(100),
              offset: const Offset(0, 8),
              blurRadius: 15,
            )
          ]
        ), 
        child: Center(child: Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1.5)))
      )
    );
  }

  Widget _buildSwitchText(String text, String action, VoidCallback onTap) {
    return Center(
      child: GestureDetector(
        onTap: onTap, 
        child: RichText(
          text: TextSpan(
            style: const TextStyle(color: Colors.blueGrey, fontSize: 14), 
            children: [
              TextSpan(text: text), 
              TextSpan(text: action, style: const TextStyle(color: Color(0xFFFF8C00), fontWeight: FontWeight.bold))
            ]
          )
        )
      )
    );
  }

  Widget _buildBackgroundBubbles() {
    return Stack(children: [
      Positioned                                                                                                                                                       (top: -20, right: -30, child: Container(width: 180, height: 180, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withAlpha(40)))),
    ]);
  }
}