import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/services/firebase/firestore_models.dart';
import '../../../core/services/firebase/firestore_repositories.dart';
import '../../../core/services/firebase/session_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../owner/presentation/modals/stock_adjust_modal.dart';

class StockKeeperDashboardScreen extends StatefulWidget {
  const StockKeeperDashboardScreen({super.key});

  @override
  State<StockKeeperDashboardScreen> createState() =>
      _StockKeeperDashboardScreenState();
}

class _StockKeeperDashboardScreenState
    extends State<StockKeeperDashboardScreen> {
  final _session = SessionService();
  final _storeRepo = StoreRepository();
  final _productRepo = ProductRepository();
  final _orderRepo = OrderRepository();

  AppUserProfile? _profile;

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
    if (t.isEmpty) return 'វស';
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
        skuCount: 42,
        totalUnits: 380,
        lowStockCount: 3,
        pendingOrders: const [],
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
            final totalUnits = products.fold<int>(
              0,
              (s, p) => s + p.stockQty,
            );
            final lowCount = products
                .where((p) => p.stockQty <= p.lowStockThreshold)
                .length;
            return StreamBuilder<List<OrderModel>>(
              stream: _orderRepo.watchOrders(storeId),
              builder: (context, orderSnap) {
                final pending = (orderSnap.data ?? const <OrderModel>[])
                    .where((o) => o.packingStatus == 'pending')
                    .toList();
                return _buildDashboard(
                  context: context,
                  storeName: store?.name.isNotEmpty == true
                      ? store!.name
                      : 'ហាងរបស់ខ្ញុំ',
                  initials: _initials(_profile?.name ?? ''),
                  skuCount: products.length,
                  totalUnits: totalUnits,
                  lowStockCount: lowCount,
                  pendingOrders: pending,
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
    required int skuCount,
    required int totalUnits,
    required int lowStockCount,
    required List<OrderModel> pendingOrders,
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
                color: AppColors.warehouseBlue,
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
                  const AppBadge(
                    label: 'អ្នកគ្រប់គ្រងស្តុក',
                    variant: AppBadgeVariant.info,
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
                backgroundColor: AppColors.warehouseBlueTint,
                child: Text(
                  initials,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.warehouseBlue,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: '+ បន្ថែម/កែស្តុក',
                  icon: Icons.inventory_outlined,
                  onPressed: () => showStockAdjustModal(context),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppButton(
                  label: 'ស្កេនបាកូដ / QR',
                  variant: AppButtonVariant.secondary,
                  icon: Icons.qr_code_scanner,
                  onPressed: () => context.push(AppRoutes.stockKeeperScanner),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.35,
            children: [
              _WarehouseKpiCard(
                title: 'មុខទំនិញ SKUs',
                icon: Icons.qr_code_2,
                value: '$skuCount',
                subtitle: 'តម្លៃសរុប: ***',
              ),
              _WarehouseKpiCard(
                title: 'ចំនួនស្តុកសរុប',
                icon: Icons.warehouse_outlined,
                value: '$totalUnits',
                subtitle: 'ឯកតាក្នុងឃ្លាំង',
              ),
              _WarehouseKpiCard(
                title: 'ស្តុកតិច',
                icon: Icons.warning_amber_rounded,
                iconColor: AppColors.statusPending,
                value: '$lowStockCount',
                subtitle: 'ត្រូវបំពេញ',
              ),
              _WarehouseKpiCard(
                title: 'រង់ចាំខ្ចប់',
                icon: Icons.local_shipping_outlined,
                iconColor: AppColors.warehouseBlue,
                value: '${pendingOrders.length}',
                subtitle: 'តម្លៃបញ្ជាទិញ: ***',
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: AppCard(
                  onTap: () => context.go(AppRoutes.stockKeeperAudit),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.fact_check_outlined,
                        color: AppColors.warehouseBlue,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'រាប់ស្តុកប្រចាំខែ',
                        style: theme.textTheme.labelLarge,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppCard(
                  onTap: () => context.go(AppRoutes.stockKeeperCodReturn),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.assignment_return_outlined,
                        color: AppColors.warehouseBlue,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'ទំនិញត្រឡប់មកវិញ',
                        style: theme.textTheme.labelLarge,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('ការបញ្ជាទិញត្រូវខ្ចប់', style: theme.textTheme.titleMedium),
              AppBadge(
                label: '${pendingOrders.length} កញ្ចប់',
                variant: AppBadgeVariant.info,
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (pendingOrders.isEmpty)
            AppCard(
              child: Text(
                'មិនទាន់មានកញ្ចប់រង់ចាំខ្ចប់ទេ។',
                style: theme.textTheme.bodySmall,
              ),
            )
          else
            ...pendingOrders.map(
              (o) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AppCard(
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.warehouseBlueTint,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.inventory_2_outlined,
                          color: AppColors.warehouseBlue,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${o.invoiceNumber} · ${o.items.length} មុខ',
                              style: theme.textTheme.titleMedium,
                            ),
                            Text(
                              'តម្លៃសរុប: *** · ចាត់ចែងដោយឃ្លាំង',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      const AppBadge(
                        label: 'ត្រូវខ្ចប់',
                        variant: AppBadgeVariant.warning,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _WarehouseKpiCard extends StatelessWidget {
  const _WarehouseKpiCard({
    required this.title,
    required this.icon,
    required this.value,
    required this.subtitle,
    this.iconColor,
  });

  final String title;
  final IconData icon;
  final String value;
  final String subtitle;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.labelMedium,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(icon, size: 18, color: iconColor ?? AppColors.warehouseBlue),
            ],
          ),
          Text(
            value,
            style: AppTheme.tabular(
              theme.textTheme.headlineMedium,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(subtitle, style: theme.textTheme.labelSmall),
        ],
      ),
    );
  }
}
