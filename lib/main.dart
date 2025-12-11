import 'package:flutter/material.dart';
import 'pages/dashboard_page.dart';
import 'pages/panduan_ibadah_page.dart';
import 'pages/sholawat_dzikir_page.dart';
import 'pages/jadwal_sholat.dart';  // ✅ TAMBAH INI!
      // ✅ Path benar

void main() {
  runApp(const TaubatApp());
}

class TaubatApp extends StatelessWidget {
  const TaubatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Taubat App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.teal,
        scaffoldBackgroundColor: const Color(0xFFF7FAF8),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black87,
          elevation: 0,
        ),
        fontFamily: 'Poppins',
      ),
      routes: {
        '/': (context) => const DashboardPage(),
        '/sholat': (context) => JadwalSholatPage(),
        '/panduan': (context) => PanduanIbadahPage(),
        '/dzikir': (context) => SholawatDzikirPage(),
       
          // ✅ SEKARANG OK!
      },
    );
  }
}
