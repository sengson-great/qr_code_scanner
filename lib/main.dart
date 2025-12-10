import 'package:flutter/material.dart';
import 'package:qr_code_scanner/pages/scanPage.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'QR Scanner',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      // routes: {
      //   "/scan": (context) => const ScanPage(),
      // },
      home: ScanPage(),
    );
  }
}
