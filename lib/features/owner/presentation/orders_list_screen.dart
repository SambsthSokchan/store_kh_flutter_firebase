import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/widgets.dart';

class OrdersListScreen extends StatefulWidget {
  const OrdersListScreen({super.key});

  @override
  State<OrdersListScreen> createState() => _OrdersListScreenState();
}

class _OrdersListScreenState extends State<OrdersListScreen> {
  String _filter = 'all';
  String _query = '';

  static const _orders = [
    (
      id: '#INV-2605',
      customer: 'សុភ័ក្រ្ត',
      meta: 'ថ្ងៃនេះ ១៤:២៥ · KHQR',
      amount: 25.50,
      payStatus: 'បានបង់ប្រាក់',
      payVariant: AppBadgeVariant.success,
      packStatus: 'រង់ចាំវេចខ្ចប់',
      packVariant: AppBadgeVariant.warning,
      isCodUnpaid: false,
      isPendingPack: true,
    ),
    (
      id: '#INV-2602',
      customer: 'កញ្ញា',
      meta: 'ថ្ងៃនេះ ១១:១០ · COD',
      amount: 18.00,
      payStatus: 'មិនទាន់បង់ប្រាក់ COD',
      payVariant: AppBadgeVariant.error,
      packStatus: 'វេចខ្ចប់រួច',
      packVariant: AppBadgeVariant.info,
      isCodUnpaid: true,
      isPendingPack: false,
    ),
    (
      id: '#INV-2601',
      customer: 'វិបុល',
      meta: 'ថ្ងៃនេះ ០៩:៤០ · សាច់ប្រាក់',
      amount: 12.00,
      payStatus: 'បានបង់ប្រាក់',
      payVariant: AppBadgeVariant.success,
      packStatus: 'វេចខ្ចប់រួច',
      packVariant: AppBadgeVariant.success,
      isCodUnpaid: false,
      isPendingPack: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filtered = _orders.where((o) {
      if (_filter == 'cod' && !o.isCodUnpaid) return false;
      if (_filter == 'pack' && !o.isPendingPack) return false;
      if (_filter == 'done' && (o.isCodUnpaid || o.isPendingPack)) return false;
      if (_query.isNotEmpty &&
          !o.id.toLowerCase().contains(_query.toLowerCase()) &&
          !o.customer.toLowerCase().contains(_query.toLowerCase())) {
        return false;
      }
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('ការបញ្ជាទិញ'),
        actions: [
          TextButton.icon(
            onPressed: () => context.push(AppRoutes.ownerCustomersCod),
            icon: const Icon(Icons.group_outlined, size: 18),
            label: const Text('អតិថិជន & COD'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.ownerCreateOrder),
        backgroundColor: AppColors.brandEmerald,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_shopping_cart),
        label: const Text('+ លក់ថ្មី'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: AppInputField(
              hintText: 'ស្វែងរកលេខវិក្កយបត្រ ឬឈ្មោះអតិថិជន...',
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
                  label: const Text('ទាំងអស់'),
                  selected: _filter == 'all',
                  onSelected: (_) => setState(() => _filter = 'all'),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('មិនទាន់បង់ប្រាក់ COD'),
                  selected: _filter == 'cod',
                  onSelected: (_) => setState(() => _filter = 'cod'),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('រង់ចាំវេចខ្ចប់'),
                  selected: _filter == 'pack',
                  onSelected: (_) => setState(() => _filter = 'pack'),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('បានបញ្ចប់'),
                  selected: _filter == 'done',
                  onSelected: (_) => setState(() => _filter = 'done'),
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
                final o = filtered[index];
                return AppCard(
                  onTap: () => context.push(AppRoutes.ownerOrderDetails),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${o.id} · ${o.customer}',
                            style: theme.textTheme.titleMedium,
                          ),
                          Text(
                            CurrencyFormatter.formatUsd(o.amount),
                            style: AppTheme.tabular(
                              theme.textTheme.titleMedium,
                              color: AppColors.brandEmeraldDark,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(o.meta, style: theme.textTheme.bodySmall),
                          Text(
                            CurrencyFormatter.formatKhrFromUsd(o.amount),
                            style: AppTheme.tabular(theme.textTheme.labelSmall),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          AppBadge(label: o.payStatus, variant: o.payVariant),
                          AppBadge(label: o.packStatus, variant: o.packVariant),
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
