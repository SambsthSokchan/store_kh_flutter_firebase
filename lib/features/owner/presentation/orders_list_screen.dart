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

class OrdersListScreen extends StatefulWidget {
  const OrdersListScreen({super.key});

  @override
  State<OrdersListScreen> createState() => _OrdersListScreenState();
}

class _OrdersListScreenState extends State<OrdersListScreen> {
  final _session = SessionService();
  final _orderRepo = OrderRepository();
  String? _storeId;
  String _filter = 'all';
  String _query = '';

  static const _demoOrders = [
    OrderModel(
      id: 'INV-2605',
      invoiceNumber: '#INV-2605',
      customerName: 'សុភ័ក្រ្ត',
      customerPhone: '012 778 990',
      items: [],
      totalUsd: 25.50,
      paymentMethod: 'KHQR',
      status: 'paid',
      packingStatus: 'pending',
    ),
    OrderModel(
      id: 'INV-2602',
      invoiceNumber: '#INV-2602',
      customerName: 'កញ្ញា',
      customerPhone: '098 441 220',
      items: [],
      totalUsd: 18.00,
      paymentMethod: 'COD',
      status: 'unpaid',
      packingStatus: 'packed',
    ),
    OrderModel(
      id: 'INV-2601',
      invoiceNumber: '#INV-2601',
      customerName: 'វិបុល',
      customerPhone: '017 332 109',
      items: [],
      totalUsd: 12.00,
      paymentMethod: 'សាច់ប្រាក់',
      status: 'paid',
      packingStatus: 'packed',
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

  List<OrderModel> _applyFilter(List<OrderModel> source) {
    return source.where((o) {
      final isCodUnpaid = o.paymentMethod == 'COD' && o.status != 'paid';
      final isPendingPack = o.packingStatus == 'pending';
      if (_filter == 'cod' && !isCodUnpaid) return false;
      if (_filter == 'pack' && !isPendingPack) return false;
      if (_filter == 'done' && (isCodUnpaid || isPendingPack)) return false;
      if (_query.isNotEmpty &&
          !o.invoiceNumber.toLowerCase().contains(_query.toLowerCase()) &&
          !o.customerName.toLowerCase().contains(_query.toLowerCase())) {
        return false;
      }
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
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
      body: _storeId == null
          ? _buildBody(context, _demoOrders)
          : StreamBuilder<List<OrderModel>>(
              stream: _orderRepo.watchOrders(_storeId!),
              builder: (context, snapshot) {
                final orders = snapshot.data ?? const <OrderModel>[];
                return _buildBody(context, orders);
              },
            ),
    );
  }

  Widget _buildBody(BuildContext context, List<OrderModel> source) {
    final theme = Theme.of(context);
    final filtered = _applyFilter(source);

    return Column(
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
              final isPaid = o.status == 'paid';
              final isPendingPack = o.packingStatus == 'pending';

              return AppCard(
                onTap: () => context.push(AppRoutes.ownerOrderDetails),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${o.invoiceNumber} · ${o.customerName}',
                          style: theme.textTheme.titleMedium,
                        ),
                        Text(
                          CurrencyFormatter.formatUsd(o.totalUsd),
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
                        Text(o.paymentMethod, style: theme.textTheme.bodySmall),
                        Text(
                          CurrencyFormatter.formatKhrFromUsd(o.totalUsd),
                          style: AppTheme.tabular(theme.textTheme.labelSmall),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        AppBadge(
                          label: isPaid
                              ? 'បានបង់ប្រាក់'
                              : (o.paymentMethod == 'COD'
                                  ? 'មិនទាន់បង់ប្រាក់ COD'
                                  : 'មិនទាន់បង់ប្រាក់'),
                          variant: isPaid ? AppBadgeVariant.success : AppBadgeVariant.error,
                        ),
                        AppBadge(
                          label: isPendingPack ? 'រង់ចាំវេចខ្ចប់' : 'វេចខ្ចប់រួច',
                          variant: isPendingPack ? AppBadgeVariant.warning : AppBadgeVariant.info,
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
