import 'package:flutter/material.dart';
import '../../theme/momo_theme.dart';
import '../home/home_screen.dart';
import '../credit/credit_hub_screen.dart';
import '../loans/loans_screen.dart';
import '../bills/bills_screen.dart';
import '../profile/profile_screen.dart';

class MainNavigationShell extends StatefulWidget {
  final int initialIndex;
  const MainNavigationShell({super.key, this.initialIndex = 0});

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  void _onTabTapped(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(onNavigateToTab: _onTabTapped),
      const CreditHubScreen(),
      const LoansScreen(),
      const BillsScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      backgroundColor: MoMoColors.navyBackground,
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: MoMoColors.cardNavy,
          border: const Border(
            top: BorderSide(color: MoMoColors.borderSubtle, width: 1),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.4),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 6.0),
            child: Row(
              children: [
                Expanded(child: _buildNavItem(0, Icons.home_rounded, 'Home')),
                Expanded(child: _buildNavItem(1, Icons.speed_rounded, 'Credit Hub', isHero: true)),
                Expanded(child: _buildNavItem(2, Icons.shopping_bag_outlined, 'Spend Limit')),
                Expanded(child: _buildNavItem(3, Icons.bolt_rounded, 'Pay Bills')),
                Expanded(child: _buildNavItem(4, Icons.person_rounded, 'Profile')),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label, {bool isHero = false}) {
    final isSelected = _currentIndex == index;

    if (isHero) {
      return GestureDetector(
        onTap: () => _onTabTapped(index),
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isSelected ? MoMoColors.yellow : MoMoColors.surfaceLight,
                shape: BoxShape.circle,
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: MoMoColors.yellow.withOpacity(0.35),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        )
                      ]
                    : null,
              ),
              child: Icon(
                icon,
                color: isSelected ? MoMoColors.textDark : MoMoColors.yellow,
                size: 20,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                color: isSelected ? MoMoColors.yellow : MoMoColors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    return InkWell(
      onTap: () => _onTabTapped(index),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? MoMoColors.yellow : MoMoColors.textSecondary,
              size: 22,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                color: isSelected ? MoMoColors.yellow : MoMoColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
