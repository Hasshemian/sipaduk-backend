import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'language_provider.dart';
import 'cooking_provider.dart';
import 'monitoring.dart'; // FIX OPSI A: Jika nama file monitoringmu adalah 'monitoring.dart'
// import 'monitoring_page.dart'; // FIX OPSI B: Hapus komen ini jika nama filemu 'monitoring_page.dart'

class CookingRecommendationPage extends StatefulWidget {
  final String menu;
  final double targetKg;

  const CookingRecommendationPage({
    super.key,
    required this.menu,
    required this.targetKg,
  });

  @override
  State<CookingRecommendationPage> createState() => _CookingRecommendationPageState();
}

class _CookingRecommendationPageState extends State<CookingRecommendationPage> {
  final String cookingUrl = "http://192.168.137.1/sipaduk/cooking.php";
  double _currentSensorWeight = 0.0;
  late Timer _sensorTimer;

  Map<String, double> getIngredientsRecommendation() {
    if (widget.menu == "Rendang") {
      return {
        "Daging Sapi (Utama)": widget.targetKg * 1.0,
        "Santan Pekat murni": widget.targetKg * 1.0,
        "Bumbu Rendang Halus": widget.targetKg * 0.25,
      };
    } else {
      return {
        "Tepung Ketan (Utama)": widget.targetKg * 1.0,
        "Gula Merah / Aren": widget.targetKg * 1.0,
        "Santan Cair": widget.targetKg * 1.5,
      };
    }
  }

  @override
  void initState() {
    super.initState();
    _sensorTimer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      try {
        final response = await http.get(Uri.parse("$cookingUrl?type=get_live_weight"));
        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          if (mounted && data['status'] == 'success') {
            setState(() {
              _currentSensorWeight = double.parse(data['berat'].toString());
            });
          }
        }
      } catch (e) {
        debugPrint("Gagal mengambil live weight: $e");
      }
    });
  }

  Future<void> _startCookingInDatabase(CookingProvider cp, LanguageProvider lp) async {
    try {
      final response = await http.post(
        Uri.parse(cookingUrl),
        body: {
          'type': 'start_cooking',
          'menu': widget.menu,
          'target_weight': widget.targetKg.toStringAsFixed(2),
        },
      );
      final data = jsonDecode(response.body);
      if (data['status'] == 'success') {
        cp.startCooking(widget.menu, widget.targetKg);
        if (!mounted) return;
        
        // Membuka halaman monitoring setelah database berhasil disinkronkan ke nilai 1
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const MonitoringPage()),
        );
      }
    } catch (e) {
      debugPrint("Gagal memulai proses memasak ke database: $e");
    }
  }

  @override
  void dispose() {
    _sensorTimer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lp = Provider.of<LanguageProvider>(context);
    final cp = Provider.of<CookingProvider>(context);
    final ingredients = getIngredientsRecommendation();

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FD),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF4A2C2A)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          lp.isEnglish ? "Ingredients Guide" : "Rekomendasi Bahan",
          style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF4A2C2A)),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 25),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLiveWeightCard(lp),
                  const SizedBox(height: 25),
                  Text(
                    lp.isEnglish 
                        ? "Recipe for ${widget.targetKg.toStringAsFixed(1)} kg ${widget.menu}:" 
                        : "Kebutuhan Bahan untuk ${widget.targetKg.toStringAsFixed(1)} kg ${widget.menu}:",
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: Color(0xFF4A2C2A)),
                  ),
                  const SizedBox(height: 15),
                  ...ingredients.entries.map((entry) => _buildIngredientItem(entry.key, entry.value)),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
          _buildBottomAction(lp, cp),
        ],
      ),
    );
  }

  Widget _buildLiveWeightCard(LanguageProvider lp) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: const Color(0xFFFDFDFF),
        borderRadius: BorderRadius.circular(35),
        boxShadow: [
          BoxShadow(color: Colors.orange.withAlpha(30), offset: const Offset(10, 10), blurRadius: 20),
          const BoxShadow(color: Colors.white, offset: Offset(-10, -10), blurRadius: 20),
        ],
      ),
      child: Column(
        children: [
          const Icon(Icons.scale, color: Colors.orange, size: 30),
          const SizedBox(height: 5),
          Text(
            "${_currentSensorWeight.toStringAsFixed(2)} kg",
            style: const TextStyle(fontSize: 42, fontWeight: FontWeight.w900, color: Color(0xFF4A2C2A)),
          ),
          Text(
            lp.isEnglish ? "CURRENT LOAD CELL TOTAL" : "TOTAL BERAT DI MESIN SEKARANG",
            style: const TextStyle(color: Colors.blueGrey, fontWeight: FontWeight.bold, fontSize: 10, letterSpacing: 0.8),
          ),
        ],
      ),
    );
  }

  Widget _buildIngredientItem(String name, double value) {
    String unit = "kg";
    String displayValue = value.toStringAsFixed(2);
    
    if (value < 0.5) {
      unit = "gram";
      displayValue = (value * 1000).toStringAsFixed(0);
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(5), blurRadius: 10, offset: const Offset(0, 5))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 22),
            const SizedBox(width: 12),
            Text(name, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF4A2C2A), fontSize: 14)),
          ]),
          Text(
            "$displayValue $unit",
            style: const TextStyle(fontWeight: FontWeight.w900, color: Colors.orange, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomAction(LanguageProvider lp, CookingProvider cp) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(topLeft: Radius.circular(35), topRight: Radius.circular(35)),
      ),
      child: SafeArea(
        child: GestureDetector(
          onTap: () => _startCookingInDatabase(cp, lp),
          child: Container(
            width: double.infinity,
            height: 65,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(25),
              gradient: const LinearGradient(colors: [Color(0xFF4A2C2A), Color(0xFF2D1816)]),
              boxShadow: [BoxShadow(color: Colors.black.withAlpha(40), blurRadius: 15, offset: const Offset(0, 8))],
            ),
            child: Center(
              child: Text(
                lp.isEnglish ? "START COOKING NOW" : "MULAI PROSES MEMASAK",
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1.2),
              ),
            ),
          ),
        ),
      ),
    );
  }
}