import 'package:flutter/material.dart';
import 'auth_screens.dart'; // Perbaikan impor agar kelas LoginScreen terdeteksi

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key}); // Diperbarui ke super parameter

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pelaporan Fasilitas Umum',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: 'Sans-Serif',
      ),
      home: const LoginScreen(),
    );
  }
}