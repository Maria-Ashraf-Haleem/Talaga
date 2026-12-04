import 'package:flutter/material.dart';
import '../../../../app/router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../auth/data/auth_repository.dart';
import '../../../inventory/presentation/screens/fridge_inventory_screen.dart';
import '../../../notifications/presentation/screens/alerts_activity_screen.dart';
import '../../../profile/presentation/screens/admin_users_screen.dart';
import '../../../profile/presentation/screens/profile_settings_screen.dart';
import '../../../shopping/presentation/screens/customer_orders_screen.dart';
import 'home_dashboard_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  final int initialIndex;

  const MainNavigationScreen({
    super.key,
    this.initialIndex = 0,
  });

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  void _switchTab(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = AuthRepository.instance.isAdmin;

    final List<Widget> tabs = isAdmin
        ? [
      HomeDashboardScreen(
        onSwitchTab: _switchTab,
        onAddItemTap: () {
          Navigator.pushNamed(context, AppRouter.addEditProduct);
        },
      ),
      FridgeInventoryScreen(
        onBackToHome: () => _switchTab(0),
      ),
      AlertsActivityScreen(
        onBackToHome: () => _switchTab(0),
      ),
      const AdminUsersScreen(),
      ProfileSettingsScreen(
        onBackToHome: () => _switchTab(0),
      ),
    ]
        : [
      const FridgeInventoryScreen(),
      const CustomerOrdersScreen(),
      const ProfileSettingsScreen(),
    ];

    if (_currentIndex >= tabs.length) {
      _currentIndex = 0;
    }

    final List<BottomNavigationBarItem> navItems = isAdmin
        ? const [
      BottomNavigationBarItem(
        icon: Icon(Icons.dashboard_outlined),
        activeIcon: Icon(Icons.dashboard_rounded),
        label: 'Dashboard',
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.inventory_2_outlined),
        activeIcon: Icon(Icons.inventory_2_rounded),
        label: 'Products',
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.notifications_none_rounded),
        activeIcon: Icon(Icons.notifications_rounded),
        label: 'Alerts',
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.people_outline_rounded),
        activeIcon: Icon(Icons.people_rounded),
        label: 'Users',
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.person_outline_rounded),
        activeIcon: Icon(Icons.person_rounded),
        label: 'Admin',
      ),
    ]
        : const [
      BottomNavigationBarItem(
        icon: Icon(Icons.storefront_outlined),
        activeIcon: Icon(Icons.storefront_rounded),
        label: 'Fridge Shop',
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.receipt_long_outlined),
        activeIcon: Icon(Icons.receipt_long_rounded),
        label: 'My Orders',
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.person_outline_rounded),
        activeIcon: Icon(Icons.person_rounded),
        label: 'Profile',
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: tabs,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: _switchTab,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          elevation: 0,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.textHint,
          selectedLabelStyle: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
          ),
          unselectedLabelStyle: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
          ),
          items: navItems,
        ),
      ),
    );
  }
}