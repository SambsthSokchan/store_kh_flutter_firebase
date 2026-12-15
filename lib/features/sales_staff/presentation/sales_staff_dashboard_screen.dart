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

class SalesStaffDashboardScreen extends StatefulWidget {
  const SalesStaffDashboardScreen({super.key});

  @override
  State<SalesStaffDashboardScreen> createState() =>
      _SalesStaffDashboardScreenState();
}

class _SalesStaffDashboardScreenState extends State<SalesStaffDashboardScreen> {
  final _session = SessionService();
  final _storeRepo = StoreRepository();
  final _orderRepo = OrderRepository();
  final _productRepo = ProductRepository();

  AppUserProfile? _profile;
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final p = await _session.getCurrentProfile(refresh: true);
    if (mounted) setState(() => _profile = p);
  }

  String _initials(String name) {
    final t = name.trim();
    if (t.isEmpty) return 'បល';
    return t.length >= 2 ? t.substring(0, 2).toUpperCase() : t;
  }

  @override
  Widget build(BuildContext context) {
    final storeId = _profile?.storeId;
    if (storeId == null || !_session.isFirebaseReady) {
      return _buildDashboard(
        context: context,
        storeName: 'ហាងសុខា មីនីម៉ាត',
        initials: _initials(_profile?.name ?? ''),
        exchangeRate: 4100,
        lowStockCount: 3,
        products: const [],
        orders: const [
          OrderModel(
            id: 'INV-2604',
            invoiceNumber: '#INV-2604',
            customerName: 'សុភ័ក្រ្ត',
            customerPhone: '',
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
            customerPhone: '',
            items: [],
            totalUsd: 18.00,
            paymentMethod: 'COD',
            status: 'unpaid',
            packingStatus: 'packed',
          ),
        ],
      );
    }

    return StreamBuilder<StoreSettings?>(
      stream: _storeRepo.watchStore(storeId),
      builder: (context, storeSnap) {
        final store = storeSnap.data;
        return StreamBuilder<List<ProductModel>>(
          stream: _productRepo.watchProducts(storeId),
          builder: (context, prodSnap) {
            final products = prodSnap.data ?? const <ProductModel>[];
            final lowCount = products
                .where((p) => p.stockQty <= p.lowStockThreshold)
                .length;
            return StreamBuilder<List<OrderModel>>(
              stream: _orderRepo.watchOrders(storeId),
              builder: (context, orderSnap) {
                final orders = orderSnap.data ?? const <OrderModel>[];
                return _buildDashboard(
                  context: context,
                  storeName: store?.name.isNotEmpty == true
                      ? store!.name
                      : 'ហាងរបស់ខ្ញុំ',
                  initials: _initials(_profile?.name ?? ''),
                  exchangeRate: store?.exchangeRate ?? 4100,
                  lowStockCount: lowCount,
                  products: products,
                  orders: orders,
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildDashboard({
    required BuildContext context,
    required String storeName,
    required String initials,
    required double exchangeRate,
    required int lowStockCount,
    required List<ProductModel> products,
    required List<OrderModel> orders,
  }) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.brandEmerald,
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: const Text(
                'S',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    storeName,
                    style: theme.textTheme.titleMedium,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Row(
                    children: [
                      const AppBadge(
                        label: 'បុគ្គលិកលក់',
                        variant: AppBadgeVariant.success,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '\$1 = ${exchangeRate.round()} ៛',
                        style: theme.textTheme.labelSmall,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => context.push(AppRoutes.ownerNotifications),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: InkWell(
              onTap: () => context.push(AppRoutes.ownerProfileSecurity),
              borderRadius: BorderRadius.circular(9999),
              child: CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.brandEmeraldTint,
                child: Text(
                  initials,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.brandEmeraldDark,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tabIndex,
        onTap: (i) => setState(() => _tabIndex = i),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'ទំព័រដើម',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.inventory_2_outlined),
            label: 'ស្តុក',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined),
            label: 'ការបញ្ជាទិញ',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.lock_outline),
            label: 'របាយការណ៍',
          ),
        ],
      ),
      body: switch (_tabIndex) {
        1 => _buildStockTab(context, products),
        2 => _buildOrdersTab(context, orders),
        3 => Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: AppCard(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.lock_outline,
                        size: 42,
                        color: AppColors.brandEmeraldDark,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'ចំណូល និងប្រាក់ចំណេញហាងសរុប (ម្ចាស់ហាងប៉ុណ្ណោះ)',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'អ្នកអាចមើលតែសង្ខេបប្រាក់លក់វេនរបស់អ្នកប៉ុណ្ណោះ។',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 14),
                      AppButton(
                        label: 'សង្ខេបប្រាក់លក់ប្រចាំថ្ងៃ',
                        onPressed: () =>
                            context.push(AppRoutes.salesStaffHandover),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        _ => ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: 'បង្កើតការលក់ថ្មី',
                        icon: Icons.point_of_sale,
                        onPressed: () =>
                            context.push(AppRoutes.ownerCreateOrder),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: AppButton(
                        label: 'ពិនិត្យស្តុក',
                        variant: AppButtonVariant.secondary,
                        icon: Icons.inventory_2_outlined,
                        onPressed: () =>
                            context.push(AppRoutes.salesStaffShareProduct),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                AppCard(
                  onTap: () => context.push(AppRoutes.salesStaffHandover),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.payments_outlined,
                        color: AppColors.brandEmeraldDark,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'សង្ខេបប្រាក់លក់ប្រចាំថ្ងៃ',
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: AppCard(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'ការបញ្ជាទិញថ្ងៃនេះ',
                                  style: theme.textTheme.labelMedium,
                                ),
                                const Icon(
                                  Icons.shopping_bag_outlined,
                                  size: 18,
                                  color: AppColors.brandEmeraldDark,
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${orders.length}',
                              style: AppTheme.tabular(
                                theme.textTheme.headlineMedium,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              'កំពុងដំណើរការ',
                              style: theme.textTheme.labelSmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppCard(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'ស្តុកតិច',
                                  style: theme.textTheme.labelMedium,
                                ),
                                const Icon(
                                  Icons.warning_amber_rounded,
                                  size: 18,
                                  color: AppColors.statusPending,
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '$lowStockCount',
                              style: AppTheme.tabular(
                                theme.textTheme.headlineMedium,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text('មុខទំនិញ', style: theme.textTheme.labelSmall),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                AppCard(
                  backgroundColor: AppColors.lightSurfaceVariant,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ចំណូលហាងសរុប (ម្ចាស់ហាងប៉ុណ្ណោះ)',
                            style: theme.textTheme.labelMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '\$*** · *** ៛',
                            style: theme.textTheme.titleMedium,
                          ),
                        ],
                      ),
                      const Icon(
                        Icons.visibility_off_outlined,
                        color: AppColors.lightOnSurfaceVariant,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('ការបញ្ជាទិញថ្មីៗ', style: theme.textTheme.titleMedium),
                    Text('ថ្ងៃនេះ', style: theme.textTheme.labelSmall),
                  ],
                ),
                const SizedBox(height: 10),
                if (orders.isEmpty)
                  AppCard(
                    child: Text(
                      'មិនទាន់មានការបញ្ជាទិញទេ។ ចុច "បង្កើតការលក់ថ្មី" ដើម្បីចាប់ផ្តើម។',
                      style: theme.textTheme.bodySmall,
                    ),
                  )
                else
                  ...orders.map((o) {
                    final isPaid = o.status == 'paid';
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: AppCard(
                        onTap: () => context.push(
                          isPaid
                              ? AppRoutes.ownerDigitalReceipt
                              : AppRoutes.salesStaffCustomer,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${o.invoiceNumber} · ${o.customerName}',
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${CurrencyFormatter.formatUsd(o.totalUsd)} · ${CurrencyFormatter.formatKhrFromUsd(o.totalUsd)} (${o.paymentMethod})',
                                    style: AppTheme.tabular(
                                      theme.textTheme.bodySmall,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            AppBadge(
                              label: isPaid ? 'បានបង់' : 'មិនទាន់បង់',
                              variant: isPaid
                                  ? AppBadgeVariant.success
                                  : AppBadgeVariant.error,
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
              ],
            ),
      },
    );
  }

  Widget _buildStockTab(BuildContext context, List<ProductModel> products) {
    final theme = Theme.of(context);
    if (products.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: AppCard(
            child: Text(
              'មិនទាន់មានទំនិញក្នុងស្តុកទេ។',
              style: theme.textTheme.bodyMedium,
            ),
          ),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: products.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final p = products[index];
        return AppCard(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.name, style: theme.textTheme.titleMedium),
                    Text(
                      '${p.sku} · ${CurrencyFormatter.formatUsd(p.sellPriceUsd)} · ស្តុក: ${p.stockQty}',
                      style: AppTheme.tabular(theme.textTheme.bodySmall),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.share_outlined),
                onPressed: () => context.push(AppRoutes.salesStaffShareProduct),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOrdersTab(BuildContext context, List<OrderModel> orders) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: AppButton(
                label: '+ បង្កើតការលក់ថ្មី',
                icon: Icons.add_shopping_cart,
                onPressed: () => context.push(AppRoutes.ownerCreateOrder),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: AppButton(
                label: 'អតិថិជន & COD',
                variant: AppButtonVariant.secondary,
                icon: Icons.group_outlined,
                onPressed: () => context.push(AppRoutes.ownerCustomersCod),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (orders.isEmpty)
          AppCard(
            child: Text(
              'មិនទាន់មានការបញ្ជាទិញទេ។',
              style: theme.textTheme.bodySmall,
            ),
          )
        else
          ...orders.map((o) {
            final isPaid = o.status == 'paid';
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                onTap: () => context.push(
                  isPaid
                      ? AppRoutes.ownerDigitalReceipt
                      : AppRoutes.salesStaffCustomer,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${o.invoiceNumber} · ${o.customerName}',
                            style: theme.textTheme.titleMedium,
                          ),
                          Text(
                            '${CurrencyFormatter.formatUsd(o.totalUsd)} (${o.paymentMethod})',
                            style: AppTheme.tabular(theme.textTheme.bodySmall),
                          ),
                        ],
                      ),
                    ),
                    AppBadge(
                      label: isPaid ? 'បានបង់' : 'មិនទាន់បង់',
                      variant:
                          isPaid ? AppBadgeVariant.success : AppBadgeVariant.error,
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}
