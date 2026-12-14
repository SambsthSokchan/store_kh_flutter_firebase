import 'package:material_ui/material_ui.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

void main() {
  runApp(const StockKhApp());
}

class StockKhApp extends StatelessWidget {
  const StockKhApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Stock Kh',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.emeraldLight(),
      scrollBehavior: const _NoStretchScrollBehavior(),
      routerConfig: appRouter,
    );
  }
}

/// Disables Android's Material 3 stretching overscroll effect when scrolling.
class _NoStretchScrollBehavior extends MaterialScrollBehavior {
  const _NoStretchScrollBehavior();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }
}
