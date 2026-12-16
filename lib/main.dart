import 'package:flutter/material.dart';
import 'views/note_view.dart';

void main() {
  runApp(const MainApp());
}

// Root aplikasi: hanya mengatur tema dan menunjuk halaman awal (View)
class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Catatan MVVM',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0F766E)),
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
      ),
      home: const NoteView(),
    );
  }
}
