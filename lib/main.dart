import 'package:flutter/material.dart';

import 'src/data/compliance_api.dart';
import 'src/data/fake_compliance_api.dart';
import 'src/presentation/lsa_verification_screen.dart';

void main() {
  runApp(MainApp(api: FakeComplianceApi()));
}

class MainApp extends StatelessWidget {
  const MainApp({super.key, required this.api});

  final ComplianceApi api;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LSA Verification',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1E4E8C)),
        useMaterial3: true,
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      home: LsaVerificationScreen(api: api),
    );
  }
}
