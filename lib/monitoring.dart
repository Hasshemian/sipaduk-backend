import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'language_provider.dart';
import 'cooking_provider.dart';

class MonitoringPage extends StatefulWidget {
  const MonitoringPage({super.key});

  @override
  State<MonitoringPage> createState() => _MonitoringPageState();
}

class _MonitoringPageState extends State<MonitoringPage> {
  final String cookingUrl = "http://192.168.137.1/sipaduk/cooking.php";
  double _currentTemp = 0.0;
  double _currentWeight = 0.0;
  String _currentSpeed = "0";
  late Timer _timer;
  final DateTime _startTime = DateTime.now();
  bool _isStopping = false; // Mencegah double click button

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 2), (timer) {
      _fetchSensorData();
    });
  }

  Future<void> _fetchSensorData() async {
    try {
      final response = await http.get(Uri.parse("$cookingUrl?type=get_monitoring"));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (mounted && data['status'] == 'success') {
          setState(() {
            _currentTemp = double.parse(data['suhu'].toString());
            _currentWeight = double.parse(data['berat'].toString());
            _currentSpeed = data['speed'].toString();
          });
        }
      }
    } catch (e) {
      debugPrint("Error monitoring: $e");
    }
  }

  // FIX UTAMA: Fungsi mengirim sinyal STOP ke database agar status_proses menjadi 0
  Future<void> _stopCookingInDatabase(CookingProvider cp, LanguageProvider lp) async {
    if (_isStopping) return;
    
    setState(() {
      _isStopping = true;
    });

    try {
      final response = await http.post(
        Uri.parse(cookingUrl),
        body: {
          'type': 'stop_cooking',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'success') {
          cp.stopCooking(); // Reset state lokal provider
          
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(lp.isEnglish ? "Machine Stopped Successfully!" : "Mesin Berhasil Dihentikan!"),
              backgroundColor: Colors.red,
            ),
          );
          Navigator.pop(context); // Kembali ke halaman sebelumnya setelah database ter-update
        }
      }
    } catch (e) {
      debugPrint("Gagal menghentikan mesin di database: $e");
    } finally {
      if (mounted) {
        setState(() {
          _isStopping = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lp = Provider.of<LanguageProvider>(context);
    final cp = Provider.of<CookingProvider>(context);

    Duration duration = DateTime.now().difference(_startTime);
    String formatDuration = "${duration.inMinutes.toString().padLeft(2, '0')}:${(duration.inSeconds % 60).toString().padLeft(2, '0')}";

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FD),
      appBar: AppBar(
        elevation: 0, backgroundColor: Colors.transparent, centerTitle: true,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF4A2C2A)), onPressed: () => Navigator.pop(context)),
        title: Text(lp.isEnglish ? "Live Monitoring" : "Monitoring Langsung", style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF4A2C2A), fontSize: 20)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
        child: Column(children: [
            _buildClayTile(
              label: lp.isEnglish ? "Duration" : "Durasi",
              value: formatDuration,
              icon: Icons.timer_rounded,
              color: Colors.indigo,
            ),
            const SizedBox(height: 20),
            
            _buildClayTile(
              label: lp.isEnglish ? "Temperature" : "Suhu Masakan",
              value: "${_currentTemp.toStringAsFixed(1)}°C",
              icon: Icons.thermostat_rounded,
              color: Colors.redAccent,
              subValue: _currentTemp > 90 ? "OPTIMAL" : "WARMING",
            ),
            const SizedBox(height: 20),

            _buildClayTile(
              label: lp.isEnglish ? "Current Weight" : "Berat Sensor",
              value: "${_currentWeight.toStringAsFixed(2)} kg",
              icon: Icons.scale_rounded,
              color: Colors.orange,
              subValue: cp.getCookingStatus(_currentWeight, lp.isEnglish),
            ),
            const SizedBox(height: 20),

            _buildClayTile(
              label: lp.isEnglish ? "Motor Speed" : "Kecepatan Motor",
              value: "$_currentSpeed RPS",
              icon: Icons.settings_suggest_rounded,
              color: Colors.teal,
            ),

            const SizedBox(height: 40),
            
            // FIX: Mengaktifkan fungsi stop sinkron database ke tombol
            GestureDetector(
              onTap: _isStopping ? null : () => _stopCookingInDatabase(cp, lp),
              child: Container(
                width: double.infinity, height: 65,
                decoration: BoxDecoration(
                  color: _isStopping ? Colors.grey[200] : const Color(0xFFFFEBEE),
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(color: Colors.red.withAlpha(30), offset: const Offset(6, 6), blurRadius: 15),
                    const BoxShadow(color: Colors.white, offset: Offset(-6, -6), blurRadius: 15),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.stop_circle_rounded, color: _isStopping ? Colors.grey : Colors.red, size: 28),
                    const SizedBox(width: 10),
                    Text(
                      _isStopping 
                          ? (lp.isEnglish ? "STOPPING..." : "MENGHENTIKAN...") 
                          : (lp.isEnglish ? "STOP MACHINE" : "HENTIKAN MESIN"), 
                      style: TextStyle(color: _isStopping ? Colors.grey : Colors.red, fontWeight: FontWeight.w900, fontSize: 16)
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 50),
        ]),
      ),
    );
  }

  Widget _buildClayTile({required String label, required String value, required IconData icon, required Color color, String? subValue}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: const Color(0xFFFDFDFF),
        borderRadius: BorderRadius.circular(35),
        boxShadow: [
          BoxShadow(color: color.withAlpha(40), offset: const Offset(10, 10), blurRadius: 20),
          const BoxShadow(color: Colors.white, offset: Offset(-10, -10), blurRadius: 20),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: color.withAlpha(20),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 35),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(color: Colors.blueGrey, fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 0.5)),
                const SizedBox(height: 2),
                Text(value, style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: color)),
                if (subValue != null)
                  Container(
                    margin: const EdgeInsets.only(top: 5),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                    decoration: BoxDecoration(color: color.withAlpha(30), borderRadius: BorderRadius.circular(10)),
                    child: Text(subValue.toUpperCase(), style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: color)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}