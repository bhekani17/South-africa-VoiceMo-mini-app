import 'package:flutter/material.dart';
import '../../theme/momo_theme.dart';
import '../home/home_screen.dart';
import '../builder/builder_screen.dart';
import '../marketplace/marketplace_screen.dart';
import '../privacy/privacy_screen.dart';
import '../../widgets/dev_log_panel.dart';
import '../../services/api_logger.dart';

class MainNavigationShell extends StatefulWidget {
  final int initialIndex;
  const MainNavigationShell({super.key, this.initialIndex = 0});

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  late int _currentIndex;
  bool _isDevPanelOpen = false;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  void _onTabTapped(int index) {
    setState(() => _currentIndex = index);
  }

  void _toggleDevPanel() {
    setState(() {
      _isDevPanelOpen = !_isDevPanelOpen;
      if (_isDevPanelOpen) {
        ApiLogger.instance.markAllRead();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(onNavigateToTab: _onTabTapped),
      const BuilderScreen(),
      const MarketplaceScreen(),
      const PrivacyScreen(),
    ];

    final mainApp = Scaffold(
      backgroundColor: MoMoColors.navyBackground,
      body: Stack(
        children: [
          IndexedStack(
            index: _currentIndex,
            children: screens,
          ),
          
          if (!_isDevPanelOpen)
            Positioned(
              top: 100,
              right: 0,
              child: GestureDetector(
                onTap: _toggleDevPanel,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: const BoxDecoration(
                    color: Colors.black87,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(8),
                      bottomLeft: Radius.circular(8),
                    ),
                    border: Border(
                      left: BorderSide(color: MoMoColors.yellow, width: 2),
                      top: BorderSide(color: MoMoColors.yellow, width: 2),
                      bottom: BorderSide(color: MoMoColors.yellow, width: 2),
                    )
                  ),
                  child: ListenableBuilder(
                    listenable: ApiLogger.instance,
                    builder: (context, _) {
                      final unreadCount = ApiLogger.instance.unreadCount;
                      return Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.terminal, color: MoMoColors.yellow, size: 16),
                          if (unreadCount > 0) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: Colors.redAccent,
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                '$unreadCount',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            )
                          ]
                        ],
                      );
                    }
                  ),
                ),
              ),
            ),
        ],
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
                Expanded(child: _buildNavItem(0, Icons.speed_rounded, 'Score')),
                Expanded(child: _buildNavItem(1, Icons.flag_rounded, 'Builder')),
                Expanded(child: _buildNavItem(2, Icons.storefront_rounded, 'Marketplace')),
                Expanded(child: _buildNavItem(3, Icons.shield_rounded, 'Privacy')),
              ],
            ),
          ),
        ),
      ),
    );

    return Material(
      color: MoMoColors.navyBackground,
      child: Stack(
        children: [
          mainApp,
          if (_isDevPanelOpen)
            Positioned.fill(
              child: GestureDetector(
                onTap: _toggleDevPanel,
                child: Container(
                  color: Colors.black54,
                ),
              ),
            ),
          AnimatedPositioned(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            top: 0,
            bottom: 0,
            right: _isDevPanelOpen ? 0 : -330,
            width: 320,
            child: DevLogPanel(
              onClose: _toggleDevPanel,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final isSelected = _currentIndex == index;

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
              size: 24,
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
