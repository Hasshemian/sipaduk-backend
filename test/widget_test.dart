import 'package:flutter_test/flutter_test.dart';
import 'package:sipaduk/main.dart';

void main() {
  testWidgets('SIPADUK app launches successfully', (WidgetTester tester) async {
    // Memberikan nilai isLoggedIn: false agar aplikasi membuka halaman Intro
    await tester.pumpWidget(const MyApp(isLoggedIn: false));
    
    // Verifikasi bahwa teks utama SIPADUK muncul
    expect(find.text('SIPADUK'), findsOneWidget);
    
    // Verifikasi tombol DAFTAR dan MASUK ada di halaman Intro
    expect(find.text('DAFTAR'), findsOneWidget);
    expect(find.text('MASUK'), findsOneWidget);
  });
  
  testWidgets('Register button navigates to auth page', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp(isLoggedIn: false));
    
    // Cari tombol DAFTAR
    final registerButton = find.text('DAFTAR');
    expect(registerButton, findsOneWidget);
    
    // Tekan tombol dan tunggu animasi selesai
    await tester.tap(registerButton);
    await tester.pumpAndSettle(); // pumpAndSettle digunakan untuk menunggu animasi transisi selesai
    
    // Verifikasi pindah ke halaman Auth (mencari teks di kartu Register)
    expect(find.text('Buat Akun'), findsOneWidget);
  });
  
  testWidgets('Login button navigates to auth page', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp(isLoggedIn: false));
    
    // Cari tombol MASUK
    final loginButton = find.text('MASUK');
    expect(loginButton, findsOneWidget);
    
    await tester.tap(loginButton);
    await tester.pumpAndSettle();
    
    // Verifikasi pindah ke halaman Auth (mencari teks di kartu Login)
    expect(find.text('Selamat Datang!'), findsOneWidget);
  });
}