import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';

/// Persistent 4-tab Warehouse Blue shell for Stock Keeper.
class StockKeeperShell extends StatelessWidget {
  const StockKeeperShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  void _onTap(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.warehouseBlue(),
      child: Scaffold(
        body: navigationShell,
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: navigationShell.currentIndex,
          onTap: _onTap,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'ទំព័រដើម',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.fact_check_outlined),
              activeIcon: Icon(Icons.fact_check),
              label: 'រាប់ស្តុក',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.assignment_return_outlined),
              activeIcon: Icon(Icons.assignment_return),
              label: 'COD ត្រឡប់',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.lock_outline),
              activeIcon: Icon(Icons.lock),
              label: 'របាយការណ៍',
            ),
          ],
        ),
      ),
    );
  }
}
