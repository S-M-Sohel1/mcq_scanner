import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../commons/constants/app_colors.dart';
import '../provider/dashboard_provider.dart';
import '../../scanner/view/scanner_screen.dart';
import '../../history/view/history_screen.dart';
import '../../profile/view/profile_screen.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => DashboardProvider(),
      child: const _DashboardContent(),
    );
  }
}

class _DashboardContent extends StatelessWidget {
  const _DashboardContent();

  static const List<Widget> _screens = [
    ScannerScreen(),
    HistoryScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<DashboardProvider>(context);

    return Scaffold(
      body: IndexedStack(index: provider.selectedIndex, children: _screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: provider.selectedIndex,
        onDestinationSelected: provider.setIndex,
        backgroundColor: Colors.white,
        indicatorColor: AppColors.primaryBlue.withOpacity(0.1),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.document_scanner_outlined),
            selectedIcon: Icon(
              Icons.document_scanner,
              color: AppColors.primaryBlue,
            ),
            label: 'Scanner',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history, color: AppColors.primaryBlue),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: AppColors.primaryBlue),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
