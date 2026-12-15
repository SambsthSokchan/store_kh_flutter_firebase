import 'package:material_ui/material_ui.dart';

import '../../../core/services/firebase/firestore_models.dart';
import '../../../core/services/firebase/firestore_repositories.dart';
import '../../../core/services/firebase/session_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/widgets.dart';
import 'modals/telegram_report_modal.dart';

class SalesProfitReportScreen extends StatefulWidget {
  const SalesProfitReportScreen({super.key});

  @override
  State<SalesProfitReportScreen> createState() =>
      _SalesProfitReportScreenState();
}

class _SalesProfitReportScreenState extends State<SalesProfitReportScreen> {
  final _session = SessionService();
  final _orderRepo = OrderRepository();
  final _productRepo = ProductRepository();
  String? _storeId;

  @override
  void initState() {
    super.initState();
    _loadStore();
  }

  Future<void> _loadStore() async {
    final id = await _session.getStoreId();
    if (mounted) setState(() => _storeId = id);
  }

  @override
  Widget build(BuildContext context) {
    if (_storeId == null || !_session.isFirebaseReady) {
      return _buildReport(
        context: context,
        grossUsd: 4820.00,
        costUsd: 3277.60,
        netProfitUsd: 1542.40,
        unpaidCodUsd: 85.00,
        cashPct: 0.45,
        khqrPct: 0.35,
        codPct: 0.20,
        topItems: const [
          ('១. អាវយឺត Stock Kh', '94 ចំនួន · \$1,128'),
          ('២. អង្ករផ្កាម្លិះ ៥គក', '62 ចំនួន · \$744'),
        ],
      );
    }

    return StreamBuilder<List<ProductModel>>(
      stream: _productRepo.watchProducts(_storeId!),
      builder: (context, prodSnap) {
        final products = prodSnap.data ?? const <ProductModel>[];
        final costById = {for (final p in products) p.id: p.costPriceUsd};

        return StreamBuilder<List<OrderModel>>(
          stream: _orderRepo.watchOrders(_storeId!),
          builder: (context, orderSnap) {
            final orders = orderSnap.data ?? const <OrderModel>[];
            final gross = orders.fold<double>(0, (s, o) => s + o.totalUsd);
            var cost = 0.0;
            final itemTotals = <String, ({int qty, double usd})>{};

            for (final o in orders) {
              for (final item in o.items) {
                final unitCost = costById[item.productId];
                cost += (unitCost ?? item.unitPriceUsd * 0.68) * item.qty;
                final prev = itemTotals[item.name];
                itemTotals[item.name] = (
                  qty: (prev?.qty ?? 0) + item.qty,
                  usd: (prev?.usd ?? 0) + (item.unitPriceUsd * item.qty),
                );
              }
            }
            if (orders.isNotEmpty && cost == 0) {
              cost = gross * 0.68;
            }
            final net = gross - cost;
            final unpaidCod = orders
                .where((o) => o.paymentMethod == 'COD' && o.status != 'paid')
                .fold<double>(0, (s, o) => s + o.totalUsd);

            final totalCount = orders.length;
            final cashCount = orders
                .where((o) => o.paymentMethod == 'សាច់ប្រាក់' || o.paymentMethod == 'Cash')
                .length;
            final khqrCount =
                orders.where((o) => o.paymentMethod == 'KHQR').length;
            final codCount =
                orders.where((o) => o.paymentMethod == 'COD').length;

            final sortedItems = itemTotals.entries.toList()
              ..sort((a, b) => b.value.usd.compareTo(a.value.usd));
            final topItems = sortedItems.take(3).indexed.map((e) {
              final idx = e.$1 + 1;
              final entry = e.$2;
              return (
                '$idx. ${entry.key}',
                '${entry.value.qty} ចំនួន · ${CurrencyFormatter.formatUsd(entry.value.usd)}',
              );
            }).toList();

            return _buildReport(
              context: context,
              grossUsd: gross,
              costUsd: cost,
              netProfitUsd: net,
              unpaidCodUsd: unpaidCod,
              cashPct: totalCount == 0 ? 0 : cashCount / totalCount,
              khqrPct: totalCount == 0 ? 0 : khqrCount / totalCount,
              codPct: totalCount == 0 ? 0 : codCount / totalCount,
              topItems: topItems,
            );
          },
        );
      },
    );
  }

  Widget _buildReport({
    required BuildContext context,
    required double grossUsd,
    required double costUsd,
    required double netProfitUsd,
    required double unpaidCodUsd,
    required double cashPct,
    required double khqrPct,
    required double codPct,
    required List<(String, String)> topItems,
  }) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('របាយការណ៍លក់ និងចំណេញ'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text('\$1 = 4,100 ៛', style: theme.textTheme.labelSmall),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Align(
            alignment: Alignment.centerLeft,
            child: AppBadge(
              label: 'ម្ចាស់ហាងប៉ុណ្ណោះ',
              variant: AppBadgeVariant.success,
              icon: Icons.lock_outline,
            ),
          ),
          const SizedBox(height: 14),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.35,
            children: [
              _ReportStatCard(
                label: 'ចំណូលដុល',
                usd: grossUsd,
                color: AppColors.lightOnBackground,
              ),
              _ReportStatCard(
                label: 'ថ្លៃដើមទំនិញ',
                usd: costUsd,
                color: AppColors.lightOnSurfaceVariant,
              ),
              _ReportStatCard(
                label: 'ប្រាក់ចំណេញសុទ្ធ',
                usd: netProfitUsd,
                color: AppColors.brandEmeraldDark,
              ),
              _ReportStatCard(
                label: 'ប្រាក់ COD រង់ចាំទទួល',
                usd: unpaidCodUsd,
                color: AppColors.statusUnpaid,
              ),
            ],
          ),
          const SizedBox(height: 16),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('សមាមាត្រវិធីទូទាត់', style: theme.textTheme.titleMedium),
                const SizedBox(height: 12),
                _ProgressRow(
                  label: 'សាច់ប្រាក់',
                  percent: cashPct,
                  color: AppColors.brandEmerald,
                ),
                const SizedBox(height: 10),
                _ProgressRow(
                  label: 'KHQR',
                  percent: khqrPct,
                  color: AppColors.warehouseBlue,
                ),
                const SizedBox(height: 10),
                _ProgressRow(
                  label: 'COD',
                  percent: codPct,
                  color: AppColors.statusPending,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('ទំនិញលក់ដាច់ជាងគេ', style: theme.textTheme.titleMedium),
                const SizedBox(height: 12),
                if (topItems.isEmpty)
                  Text(
                    'មិនទាន់មានទិន្នន័យលក់នៅឡើយទេ។',
                    style: theme.textTheme.bodySmall,
                  )
                else
                  ...List.generate(topItems.length, (i) {
                    final item = topItems[i];
                    return Column(
                      children: [
                        if (i > 0) const Divider(height: 18),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                item.$1,
                                style: theme.textTheme.bodyLarge,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Text(
                              item.$2,
                              style: AppTheme.tabular(
                                theme.textTheme.labelLarge,
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  }),
              ],
            ),
          ),
          const SizedBox(height: 18),
          AppButton(
            label: 'ផ្ញើរបាយការណ៍ទៅ Telegram',
            icon: Icons.send_outlined,
            onPressed: () => showTelegramReportModal(context),
          ),
        ],
      ),
    );
  }
}

class _ReportStatCard extends StatelessWidget {
  const _ReportStatCard({
    required this.label,
    required this.usd,
    required this.color,
  });

  final String label;
  final double usd;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: theme.textTheme.labelMedium),
          Text(
            CurrencyFormatter.formatUsd(usd),
            style: AppTheme.tabular(
              theme.textTheme.titleLarge,
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            CurrencyFormatter.formatKhrFromUsd(usd),
            style: AppTheme.tabular(theme.textTheme.labelSmall),
          ),
        ],
      ),
    );
  }
}

class _ProgressRow extends StatelessWidget {
  const _ProgressRow({
    required this.label,
    required this.percent,
    required this.color,
  });

  final String label;
  final double percent;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: theme.textTheme.bodyMedium),
            Text(
              '${(percent * 100).round()}%',
              style: AppTheme.tabular(theme.textTheme.labelLarge),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(9999),
          child: LinearProgressIndicator(
            value: percent,
            minHeight: 8,
            backgroundColor: AppColors.lightSurfaceVariant,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}
