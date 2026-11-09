import 'package:flutter/material.dart';

void main() {
  runApp(const ItqanApp());
}

class ItqanApp extends StatelessWidget {
  const ItqanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'إِتْقَان',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1B5E20)),
        useMaterial3: true,
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          body: Center(
            child: Text(
              'إِتْقَان\nمتابعة الحفظ — المدرسة القرآنية',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ),
    );
  }
}
