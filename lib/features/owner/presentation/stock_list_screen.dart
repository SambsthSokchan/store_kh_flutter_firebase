import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/widgets.dart';
import 'modals/stock_adjust_modal.dart';

class StockListScreen extends StatefulWidget {
  const StockListScreen({super.key});

  @override
  State<StockListScreen> createState() => _StockListScreenState();
}

class _StockListScreenState extends State<StockListScreen> {
  String _filter = 'all'; // 'all', 'low', 'out'
  String _query = '';

  static const _items = [
    (
      name: 'អាវយឺត Stock Kh',
      sku: 'SK-TS01',
      price: 12.00,
      cost: 6.50,
      stock: 24,
      icon: Icons.checkroom,
    ),
    (
      name: 'អង្ករផ្កាម្លិះ ៥គក',
      sku: 'SKU-004',
      price: 12.00,
      cost: 9.00,
      stock: 2,
      icon: Icons.rice_bowl_outlined,
    ),
    (
      name: 'កាហ្វេឡាតេទឹកកក',
      sku: 'SKU-027',
      price: 4.50,
      cost: 2.20,
      stock: 3,
      icon: Icons.local_cafe_outlined,
    ),
    (
      name: 'ទឹកដោះគោខាប់ ៣៨០ក្រ',
      sku: 'SKU-019',
      price: 2.50,
      cost: 1.60,
      stock: 0,
      icon: Icons.local_drink_outlined,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filtered = _items.where((item) {
      if (_filter == 'low' && (item.stock == 0 || item.stock > 5)) return false;
      if (_filter == 'out' && item.stock != 0) return false;
      if (_query.isNotEmpty &&
          !item.name.toLowerCase().contains(_query.toLowerCase()) &&
          !item.sku.toLowerCase().contains(_query.toLowerCase())) {
        return false;
      }
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('ស្តុកទំនិញ'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text('\$1 = 4,100 ៛', style: theme.textTheme.labelSmall),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.ownerAddEditProduct),
        backgroundColor: AppColors.brandEmerald,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('+ បន្ថែមទំនិញ'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: AppInputField(
              hintText: 'ស្វែងរកទំនិញ ឬលេខកូដ SKU...',
              prefixIcon: const Icon(Icons.search),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('ទាំងអស់ (42)'),
                  selected: _filter == 'all',
                  onSelected: (_) => setState(() => _filter = 'all'),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('ជិតអស់ស្តុក (3)'),
                  selected: _filter == 'low',
                  onSelected: (_) => setState(() => _filter = 'low'),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('អស់ស្តុក (1)'),
                  selected: _filter == 'out',
                  onSelected: (_) => setState(() => _filter = 'out'),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
              itemCount: filtered.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final item = filtered[index];
                final badgeVariant = item.stock == 0
                    ? AppBadgeVariant.error
                    : item.stock <= 5
                    ? AppBadgeVariant.warning
                    : AppBadgeVariant.success;
                final stockLabel = item.stock == 0
                    ? 'អស់ស្តុក: 0'
                    : 'ស្តុក: ${item.stock}';

                return AppCard(
                  onTap: () => context.push(AppRoutes.ownerProductDetail),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppColors.lightSurfaceVariant,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          item.icon,
                          color: AppColors.brandEmeraldDark,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.name, style: theme.textTheme.titleMedium),
                            Text(item.sku, style: theme.textTheme.labelSmall),
                            const SizedBox(height: 4),
                            Text(
                              '${CurrencyFormatter.formatUsd(item.price)} / ${CurrencyFormatter.formatKhrFromUsd(item.price)} · តម្លៃដើម: ${CurrencyFormatter.formatUsd(item.cost)}',
                              style: AppTheme.tabular(
                                theme.textTheme.bodySmall,
                              ),
                            ),
                            const SizedBox(height: 6),
                            AppBadge(label: stockLabel, variant: badgeVariant),
                          ],
                        ),
                      ),
                      Column(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.share_outlined, size: 20),
                            onPressed: () =>
                                context.push(AppRoutes.salesStaffShareProduct),
                          ),
                          TextButton(
                            onPressed: () => showStockAdjustModal(context),
                            child: const Text('+ ស្តុក'),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
