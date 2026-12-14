import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import 'modals/confirm_audit_modal.dart';

class StockCountAuditScreen extends StatefulWidget {
  const StockCountAuditScreen({super.key});

  @override
  State<StockCountAuditScreen> createState() => _StockCountAuditScreenState();
}

class _StockCountAuditScreenState extends State<StockCountAuditScreen> {
  final List<int> _actualCounts = [24, 8, 15];
  static const _items = [
    (name: 'អាវយឺត Stock Kh', sku: 'SK-TS01', systemQty: 24),
    (name: 'អង្ករផ្កាម្លិះ ៥គក', sku: 'SKU-004', systemQty: 10),
    (name: 'កាហ្វេឡាតេទឹកកក', sku: 'SKU-027', systemQty: 15),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('រាប់ស្តុកប្រចាំខែ'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: AppBadge(
                label: 'បានរាប់ 12 / 42 SKUs',
                variant: AppBadgeVariant.info,
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: AppButton(
            label: 'រក្សាទុកលទ្ធផលរាប់ស្តុក',
            icon: Icons.fact_check_outlined,
            onPressed: () => showConfirmAuditModal(context),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              const Expanded(
                child: AppInputField(
                  hintText: 'ស្វែងរកឈ្មោះ ឬ SKU...',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
              const SizedBox(width: 10),
              IconButton.filledTonal(
                onPressed: () => context.push(AppRoutes.stockKeeperScanner),
                icon: const Icon(Icons.qr_code_scanner),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...List.generate(_items.length, (i) {
            final item = _items[i];
            final actual = _actualCounts[i];
            final diff = actual - item.systemQty;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.name,
                                style: theme.textTheme.titleMedium,
                              ),
                              Text(item.sku, style: theme.textTheme.labelSmall),
                            ],
                          ),
                        ),
                        AppBadge(
                          label: diff == 0 ? 'ត្រឹមត្រូវ ✓' : '$diff បាត់បង់',
                          variant: diff == 0
                              ? AppBadgeVariant.success
                              : AppBadgeVariant.error,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'ស្តុកក្នុងប្រព័ន្ធ: ${item.systemQty} · តម្លៃ: ***',
                      style: AppTheme.tabular(theme.textTheme.bodySmall),
                    ),
                    const Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'ស្តុកជាក់ស្តែង',
                          style: theme.textTheme.labelLarge,
                        ),
                        Row(
                          children: [
                            IconButton.outlined(
                              icon: const Icon(Icons.remove, size: 18),
                              onPressed: () => setState(() {
                                if (_actualCounts[i] > 0) _actualCounts[i]--;
                              }),
                            ),
                            SizedBox(
                              width: 40,
                              child: Text(
                                '$actual',
                                textAlign: TextAlign.center,
                                style: AppTheme.tabular(
                                  theme.textTheme.titleLarge,
                                  color: AppColors.warehouseBlue,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            IconButton.filled(
                              icon: const Icon(Icons.add, size: 18),
                              onPressed: () =>
                                  setState(() => _actualCounts[i]++),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
