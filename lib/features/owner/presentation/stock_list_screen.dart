import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/services/firebase/firestore_models.dart';
import '../../../core/services/firebase/firestore_repositories.dart';
import '../../../core/services/firebase/session_service.dart';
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
  final _session = SessionService();
  final _productRepo = ProductRepository();
  String? _storeId;
  String _filter = 'all'; // 'all', 'low', 'out'
  String _query = '';

  static const _demoItems = [
    ProductModel(
      id: 'demo-1',
      name: 'អាវយឺត Stock Kh',
      sku: 'SK-TS01',
      category: 'សម្លៀកបំពាក់',
      sellPriceUsd: 12.00,
      costPriceUsd: 6.50,
      stockQty: 24,
    ),
    ProductModel(
      id: 'demo-2',
      name: 'អង្ករផ្កាម្លិះ ៥គក',
      sku: 'SKU-004',
      category: 'គ្រឿងឧបភោគបរិភោគ',
      sellPriceUsd: 12.00,
      costPriceUsd: 9.00,
      stockQty: 2,
    ),
    ProductModel(
      id: 'demo-3',
      name: 'កាហ្វេឡាតេទឹកកក',
      sku: 'SKU-027',
      category: 'ភេសជ្ជៈ',
      sellPriceUsd: 4.50,
      costPriceUsd: 2.20,
      stockQty: 3,
    ),
    ProductModel(
      id: 'demo-4',
      name: 'ទឹកដោះគោខាប់ ៣៨០ក្រ',
      sku: 'SKU-019',
      category: 'គ្រឿងឧបភោគបរិភោគ',
      sellPriceUsd: 2.50,
      costPriceUsd: 1.60,
      stockQty: 0,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadStore();
  }

  Future<void> _loadStore() async {
    final id = await _session.getStoreId();
    if (mounted) setState(() => _storeId = id);
  }

  List<ProductModel> _applyFilter(List<ProductModel> source) {
    return source.where((item) {
      if (_filter == 'low' &&
          (item.stockQty == 0 || item.stockQty > item.lowStockThreshold)) {
        return false;
      }
      if (_filter == 'out' && item.stockQty != 0) return false;
      if (_query.isNotEmpty &&
          !item.name.toLowerCase().contains(_query.toLowerCase()) &&
          !item.sku.toLowerCase().contains(_query.toLowerCase())) {
        return false;
      }
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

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
      body: _storeId == null
          ? _buildBody(context, _demoItems)
          : StreamBuilder<List<ProductModel>>(
              stream: _productRepo.watchProducts(_storeId!),
              builder: (context, snapshot) {
                final items = snapshot.data ?? const <ProductModel>[];
                return _buildBody(context, items);
              },
            ),
    );
  }

  Widget _buildBody(BuildContext context, List<ProductModel> allItems) {
    final theme = Theme.of(context);
    final filtered = _applyFilter(allItems);
    final lowCount = allItems
        .where((i) => i.stockQty > 0 && i.stockQty <= i.lowStockThreshold)
        .length;
    final outCount = allItems.where((i) => i.stockQty == 0).length;

    return Column(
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
                label: Text('ទាំងអស់ (${allItems.length})'),
                selected: _filter == 'all',
                onSelected: (_) => setState(() => _filter = 'all'),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: Text('ជិតអស់ស្តុក ($lowCount)'),
                selected: _filter == 'low',
                onSelected: (_) => setState(() => _filter = 'low'),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: Text('អស់ស្តុក ($outCount)'),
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
              final badgeVariant = item.stockQty == 0
                  ? AppBadgeVariant.error
                  : item.stockQty <= item.lowStockThreshold
                      ? AppBadgeVariant.warning
                      : AppBadgeVariant.success;
              final stockLabel = item.stockQty == 0
                  ? 'អស់ស្តុក: 0'
                  : 'ស្តុក: ${item.stockQty}';

              return AppCard(
                onTap: () =>
                    context.push(AppRoutes.ownerProductDetail, extra: item),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.lightSurfaceVariant,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.inventory_2_outlined,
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
                            '${CurrencyFormatter.formatUsd(item.sellPriceUsd)} / ${CurrencyFormatter.formatKhrFromUsd(item.sellPriceUsd)} · តម្លៃដើម: ${CurrencyFormatter.formatUsd(item.costPriceUsd)}',
                            style: AppTheme.tabular(theme.textTheme.bodySmall),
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
                          onPressed: () => showStockAdjustModal(
                            context,
                            productId: item.id,
                          ),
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
    );
  }
}
