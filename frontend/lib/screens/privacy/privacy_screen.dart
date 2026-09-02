import 'package:flutter/material.dart';
import '../../theme/momo_theme.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MoMoColors.navyBackground,
      appBar: AppBar(
        backgroundColor: MoMoColors.navyBackground,
        title: const Text('Data & Privacy', style: TextStyle(color: MoMoColors.textPrimary)),
        elevation: 0,
      ),
      body: Center(
        child: Text('Consent management for third parties will go here', style: TextStyle(color: MoMoColors.textSecondary)),
      ),
    );
  }
}
