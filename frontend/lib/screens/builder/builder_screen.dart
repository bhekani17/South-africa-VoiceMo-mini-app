import 'package:flutter/material.dart';
import '../../theme/momo_theme.dart';

class BuilderScreen extends StatelessWidget {
  const BuilderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MoMoColors.navyBackground,
      appBar: AppBar(
        backgroundColor: MoMoColors.navyBackground,
        title: const Text('Credit Builder', style: TextStyle(color: MoMoColors.textPrimary)),
        elevation: 0,
      ),
      body: Center(
        child: Text('Builder Missions & Quizzes will go here', style: TextStyle(color: MoMoColors.textSecondary)),
      ),
    );
  }
}
