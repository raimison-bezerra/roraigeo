import 'package:flutter/material.dart';
import 'screens/selecao_screen.dart';

void main() {
  runApp(const RoraiGeoApp());
}

class RoraiGeoApp extends StatelessWidget {
  const RoraiGeoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RoraiGeo RTK',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1565C0),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const SelecaoScreen(),
    );
  }
}
