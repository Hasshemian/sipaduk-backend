import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // Wajib untuk fitur ganti bahasa
import 'auth_page.dart';
import 'language_provider.dart'; // Pastikan file provider sudah dibuat

class IntroPage extends StatefulWidget {
  const IntroPage({super.key});

  @override
  State<IntroPage> createState() => _IntroPageState();
}

class _IntroPageState extends State<IntroPage> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _isAnimating = false;
  Offset _tapPosition = Offset.zero;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _startTransition(TapDownDetails details, int initialPage) {
    setState(() {
      _tapPosition = details.globalPosition;
      _isAnimating = true;
    });
    _controller.forward().then((_) {
      Navigator.push(
        context,
        PageRouteBuilder(
          pageBuilder: (context, anim, secondaryAnim) => AuthPage(initialPage: initialPage),
          transitionsBuilder: (context, anim, secondaryAnim, child) => 
              FadeTransition(opacity: anim, child: child),
        ),
      ).then((_) {
        setState(() => _isAnimating = false);
        _controller.reset();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    // Memanggil LanguageProvider
    final lp = Provider.of<LanguageProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F2),
      body: Stack(
        children: [
          // Dekorasi Background
          Positioned(
            top: -50,
            left: -50,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                color: const Color(0xFFFFE0BD).withAlpha(128),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(flex: 3),
              Center(
                child: SizedBox(
                  width: 250,
                  height: 250,
                  child: Image.asset('assets/images/logo.png', fit: BoxFit.contain),
                ),
              ),
              const SizedBox(height: 50),
              const Text(
                "SIPADUK",
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 40, 
                  fontWeight: FontWeight.w900, 
                  color: Color(0xFF4A2C2A),
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                lp.isEnglish 
                    ? "Automatic Food Stirring Machine" 
                    : "Mesin Pengaduk Masakan Otomatis",
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 15, 
                  color: Colors.orange[800],
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(flex: 2),
              
              // Tombol MASUK (Halaman 0)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: GestureDetector(
                  onTapDown: (details) => _startTransition(details, 0),
                  child: Container(
                    width: double.infinity,
                    height: 65,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF8C00),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFF8C00).withAlpha(100),
                          offset: const Offset(0, 10),
                          blurRadius: 20,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        lp.isEnglish ? "LOGIN" : "MASUK", 
                        style: const TextStyle(
                          fontFamily: 'Poppins', 
                          color: Colors.white, 
                          fontWeight: FontWeight.w900, 
                          fontSize: 18
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 15),
              
              // Tombol DAFTAR (Halaman 1)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: GestureDetector(
                  onTapDown: (details) => _startTransition(details, 1),
                  child: Container(
                    width: double.infinity,
                    height: 65,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.orange.withAlpha(25), 
                          offset: const Offset(0, 5), 
                          blurRadius: 10
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        lp.isEnglish ? "REGISTER" : "DAFTAR", 
                        style: const TextStyle(
                          fontFamily: 'Poppins', 
                          color: Color(0xFFFF8C00), 
                          fontWeight: FontWeight.w900, 
                          fontSize: 18
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const Spacer(),
              const Text(
                "v1.0.0", 
                style: TextStyle(
                  fontFamily: 'Poppins', 
                  color: Colors.orangeAccent, 
                  fontSize: 12
                )
              ),
              const SizedBox(height: 30),
            ],
          ),
          
          // Animasi Reveal saat tombol ditekan
          if (_isAnimating)
            AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return CustomPaint(
                  painter: CircularRevealPainter(
                    fraction: _controller.value,
                    center: _tapPosition,
                    color: const Color(0xFFFF8C00),
                  ),
                  child: Container(),
                );
              },
            ),
        ],
      ),
    );
  }
}

class CircularRevealPainter extends CustomPainter {
  final double fraction;
  final Offset center;
  final Color color;
  CircularRevealPainter({required this.fraction, required this.center, required this.color});
  
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    double maxRadius = size.height > size.width ? size.height * 2.5 : size.width * 2.5;
    canvas.drawCircle(center, maxRadius * fraction, paint);
  }
  
  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}