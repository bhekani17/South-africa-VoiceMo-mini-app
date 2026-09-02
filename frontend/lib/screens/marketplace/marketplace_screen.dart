import 'package:flutter/material.dart';
import '../../theme/momo_theme.dart';

class MarketplaceScreen extends StatelessWidget {
  const MarketplaceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MoMoColors.navyBackground,
      appBar: AppBar(
        backgroundColor: MoMoColors.navyBackground,
        title: const Text('Partner Offers', style: TextStyle(color: MoMoColors.textLight)),
        elevation: 0,
      ),
      body: Center(
        child: Text('Third-party loan & partner offers will go here', style: TextStyle(color: MoMoColors.textSecondary)),
      ),
    );
  }
}
