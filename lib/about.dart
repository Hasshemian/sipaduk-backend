import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'language_provider.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Memanggil LanguageProvider untuk deteksi bahasa
    final lp = Provider.of<LanguageProvider>(context);

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Gambar Mesin diperbesar
          _buildRevealItem(
            child: Container(
              height: 300,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                image: const DecorationImage(
                  image: AssetImage('assets/images/mesin.jpg'),
                  fit: BoxFit.cover,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(25),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  )
                ],
              ),
            ),
          ),
          const SizedBox(height: 35),

          // 2. JUDUL DESKRIPSI
          _buildRevealItem(
            child: Text(
              lp.isEnglish ? "Getting to Know SIPADUK Better" : "Mengenal SIPADUK Lebih Dalam",
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: Color(0xFF4A2C2A),
              ),
            ),
          ),
          const SizedBox(height: 15),

          // 3. DESKRIPSI TEKNIS (Multibahasa)
          _buildRevealItem(
            child: _buildInfoCard(
              lp.isEnglish ? "Kitchen Efficiency Innovation" : "Inovasi Efisiensi Dapur",
              lp.isEnglish
                  ? "SIPADUK is a solution for culinary SMEs in Batam (such as dodol and rendang) that still use manual stirring methods. This machine is designed to overcome physical fatigue, stirring inconsistency, and the risk of burnt food due to long viscous stirring processes (2-4 hours)."
                  : "SIPADUK hadir sebagai solusi atas permasalahan UMKM kuliner di Batam (seperti dodol dan rendang) yang masih menggunakan metode pengadukan manual. Mesin ini dirancang untuk mengatasi kelelahan fisik, ketidakkonsistenan adukan, dan risiko masakan gosong akibat proses pengadukan kental yang memakan waktu lama (2-4 jam).",
            ),
          ),
          const SizedBox(height: 15),
          _buildRevealItem(
            child: _buildInfoCard(
              lp.isEnglish ? "Control & Monitoring System" : "Sistem Kendali & Monitoring",
              lp.isEnglish
                  ? "This machine integrates a microcontroller as the control brain with an IoT-based monitoring system. Users can monitor motor rotation (RPM) and cooking temperature in real-time through the application, providing full control over the cooking process."
                  : "Mesin ini mengintegrasikan mikrokontroler sebagai otak kendali dengan sistem monitoring berbasis IoT. Pengguna dapat memantau putaran motor (RPM) dan suhu masakan secara *real-time* melalui aplikasi, memberikan kendali penuh atas proses memasak.",
            ),
          ),
          const SizedBox(height: 15),
          _buildRevealItem(
            child: _buildInfoCard(
              lp.isEnglish ? "Temperature & Speed Sensors" : "Sensor Suhu & Kecepatan",
              lp.isEnglish
                  ? "Uses a Thermocouple Type-K temperature sensor for high precision, and a speed sensor (Rotary Encoder) to measure RPM. Data from both sensors are processed by the microcontroller to maintain stirring stability."
                  : "Menggunakan sensor suhu Thermocouple Type-K yang dicelupkan untuk presisi tinggi, dan sensor kecepatan (Rotary Encoder) untuk mengukur RPM. Data dari kedua sensor ini diproses oleh mikrokontroler untuk menjaga stabilitas adukan.",
            ),
          ),
          const SizedBox(height: 15),
          _buildRevealItem(
            child: _buildInfoCard(
              lp.isEnglish ? "Stirring Mechanism" : "Mekanisme Pengaduk",
              lp.isEnglish
                  ? "Specifically designed for thick dishes, using anchor or paddle type stirrers with scrappers that attach to the wok wall. This mechanism ensures no ingredients settle and burn."
                  : "Didesain khusus untuk masakan kental, menggunakan pengaduk tipe *anchor* atau *paddle* dengan *scrapper* (pengikis) yang menempel pada dinding kuali. Mekanisme ini memastikan tidak ada bahan yang mengendap dan terbakar (gosong).",
            ),
          ),
          const SizedBox(height: 15),
          _buildRevealItem(
            child: _buildInfoCard(
              lp.isEnglish ? "Power Transmission System" : "Sistem Transmisi Daya",
              lp.isEnglish
                  ? "Uses an AC motor supported by a gearbox and a pulley-belt system to double the torque. This is necessary because thick cooking requires high torque with low rotation speed."
                  : "Menggunakan motor AC yang didukung oleh *gearbox* dan sistem *pulley* serta *belt* untuk menggandakan torsi. Hal ini diperlukan karena pengadukan masakan kental membutuhkan torsi tinggi dengan kecepatan putaran rendah.",
            ),
          ),

          const SizedBox(height: 120), // Spasi agar tidak tertutup nav panel
        ],
      ),
    );
  }

  Widget _buildInfoCard(String title, String desc) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.withAlpha(15),
            blurRadius: 10,
            offset: const Offset(0, 5),
          )
        ],
        border: Border.all(color: Colors.orange.withAlpha(30)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 15,
              fontWeight: FontWeight.w900,
              color: Color(0xFFFF8C00),
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            desc,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13,
              color: Colors.blueGrey,
              height: 1.6,
            ),
            textAlign: TextAlign.justify,
          ),
        ],
      ),
    );
  }

  // Helper Animasi Pop Up Sederhana (tween-based)
  Widget _buildRevealItem({required Widget child}) {
    return TweenAnimationBuilder(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 900),
      builder: (context, double value, child) {
        return Opacity(
          opacity: value,
          child: Transform.scale(
            scale: 0.85 + (0.15 * value),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}