import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'language_provider.dart';
import 'cooking_recommendation.dart'; // Import halaman baru

class CookingSetupPage extends StatefulWidget {
  const CookingSetupPage({super.key});
  @override
  State<CookingSetupPage> createState() => _CookingSetupPageState();
}

class _CookingSetupPageState extends State<CookingSetupPage> {
  String selectedMenu = "Rendang";
  final TextEditingController _weightCtrl = TextEditingController();

  @override
  void dispose() {
    _weightCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lp = Provider.of<LanguageProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF4A2C2A)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          lp.isEnglish ? "Cooking Target" : "Target Memasak",
          style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF4A2C2A)),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
        child: Column(
          children: [
            const SizedBox(height: 20),
            _buildDropdown(lp),
            const SizedBox(height: 25),
            _buildWeightInput(lp),
            const SizedBox(height: 50),
            _buildNextButton(lp),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdown(LanguageProvider lp) {
    return _clayDecoration(
      child: DropdownButtonFormField<String>(
        value: selectedMenu,
        decoration: InputDecoration(
          border: InputBorder.none,
          labelText: lp.isEnglish ? "Select Dish" : "Pilih Masakan",
          labelStyle: const TextStyle(fontWeight: FontWeight.bold),
        ),
        items: ["Rendang", "Dodol"]
            .map((val) => DropdownMenuItem(value: val, child: Text(val, style: const TextStyle(fontWeight: FontWeight.bold))))
            .toList(),
        onChanged: (val) => setState(() => selectedMenu = val!),
      ),
    );
  }

  Widget _buildWeightInput(LanguageProvider lp) {
    return _clayDecoration(
      child: TextField(
        controller: _weightCtrl,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF4A2C2A)),
        decoration: InputDecoration(
          labelText: lp.isEnglish ? "How many kg do you want to cook?" : "Berapa kg yang ingin dimasak?",
          labelStyle: const TextStyle(fontWeight: FontWeight.bold),
          border: InputBorder.none,
          prefixIcon: const Icon(Icons.restaurant_menu, color: Colors.orange),
          suffixText: "kg",
          suffixStyle: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
        ),
      ),
    );
  }

  Widget _clayDecoration({required Widget child}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBF8),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.orange.withAlpha(20), offset: const Offset(5, 5), blurRadius: 10),
          const BoxShadow(color: Colors.white, offset: Offset(-5, -5), blurRadius: 10),
        ],
      ),
      child: child,
    );
  }

  Widget _buildNextButton(LanguageProvider lp) {
    return GestureDetector(
      onTap: () {
        double targetKg = double.tryParse(_weightCtrl.text) ?? 0;
        if (targetKg > 0) {
          // Pindah ke halaman rekomendasi bumbu dengan membawa data menu dan target kg
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CookingRecommendationPage(
                menu: selectedMenu,
                targetKg: targetKg,
              ),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(lp.isEnglish ? "Please enter a valid weight" : "Harap masukkan berat target yang valid"),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      child: Container(
        width: double.infinity,
        height: 65,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(25),
          gradient: const LinearGradient(colors: [Color(0xFFFFAD42), Color(0xFFFF8C00)]),
          boxShadow: [BoxShadow(color: Colors.orange.withAlpha(80), blurRadius: 15, offset: const Offset(0, 8))],
        ),
        child: Center(
          child: Text(
            lp.isEnglish ? "NEXT" : "SELANJUTNYA",
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1.5),
          ),
        ),
      ),
    );
  }
}