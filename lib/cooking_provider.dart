import 'package:flutter/material.dart';

class CookingProvider extends ChangeNotifier {
  // --- STATE VARIABLES ---
  bool _isCooking = false;
  String _selectedMenu = "Rendang";
  double _initialWeight = 0; // Merepresentasikan 'W' dalam rumus SNI

  // --- GETTERS (SOLUSI FIX ERROR) ---
  // Menambahkan getter agar variabel privat dapat diakses dari luar file
  bool get isCooking => _isCooking;
  String get selectedMenu => _selectedMenu;
  double get initialWeight => _initialWeight; 

  // --- ACTIONS ---

  /// Memulai proses memasak dan menyimpan berat awal
  void startCooking(String menu, double weight) {
    _selectedMenu = menu;
    _initialWeight = weight;
    _isCooking = true;
    notifyListeners();
  }

  /// Menghentikan proses mesin
  void stopCooking() {
    _isCooking = false;
    notifyListeners();
  }

  // --- LOGIKA TEKNIS KADAR AIR ---

  /// Menentukan status kematangan berdasarkan rumus SNI 01-2891-1992
  /// Menggunakan threshold dari penelitian Refdi (2023)
  String getCookingStatus(double currentWeight, bool isEnglish) {
    if (_initialWeight <= 0) return "-";
    
    // 1. Hitung Kehilangan Bobot (W1 dalam SNI)
    double weightLoss = _initialWeight - currentWeight;

    // 2. Konversi Kehilangan Berat ke Persentase Kadar Air
    // Rumus: Moisture = 100 - ((berat_hilang / berat_awal) * 100)
    double moisturePercentage = 100 - ((weightLoss / _initialWeight) * 100);

    if (_selectedMenu == "Rendang") {
      // Data Moisture Content Berdasarkan Tabel 8 Jurnal Refdi
      
      // Jika kadar air sisa ~29.27%
      if (moisturePercentage <= 30.0) {
        return isEnglish ? "Rendang (Done)" : "Tahap Rendang (Matang)";
      } 
      // Jika kadar air sisa ~44.42%
      else if (moisturePercentage <= 45.0) {
        return isEnglish ? "Kalio Stage" : "Tahap Kalio";
      } 
      // Jika kadar air sisa ~59.25%
      else {
        return isEnglish ? "Gulai Stage" : "Tahap Gulai";
      }
    }

    return isEnglish ? "Processing..." : "Sedang Diproses...";
  }

  /// Mendapatkan nilai numerik kadar air untuk keperluan monitoring
  double getMoistureValue(double currentWeight) {
    if (_initialWeight <= 0) return 0;
    double weightLoss = _initialWeight - currentWeight;
    double val = 100 - ((weightLoss / _initialWeight) * 100);
    return val < 0 ? 0 : val; // Menghindari nilai negatif jika ada fluktuasi sensor
  }
}