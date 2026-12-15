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
import 'modals/upgrade_plan_modal.dart';

class OwnerDashboardScreen extends StatefulWidget {
  const OwnerDashboardScreen({super.key});

  @override
  State<OwnerDashboardScreen> createState() => _OwnerDashboardScreenState();
}

class _OwnerDashboardScreenState extends State<OwnerDashboardScreen> {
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
    final profile = await _session.getCurrentProfile(refresh: true);
    if (mounted) setState(() => _profile = profile);
  }

  String _initials(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'សខ';
    return trimmed.length >= 2 ? trimmed.substring(0, 2).toUpperCase() : trimmed;
  }

  @override
  Widget build(BuildContext context) {
    final storeId = _profile?.storeId;
    if (storeId == null || !_session.isFirebaseReady) {
      return _buildDashboard(
        context: context,
        storeName: 'ហាងសុខា មីនីម៉ាត',
        initials: 'សខ',
        exchangeRate: 4100,
        revenueUsd: 4820,
        profitUsd: 1542.40,
        orderCount: 184,
        unpaidCodCount: 4,
        lowStockProducts: const [
          ProductModel(
            id: 'demo-1',
            name: 'អង្ករផ្កាម្លិះ ៥គក',
            sku: 'SKU-004',
            category: '',
            sellPriceUsd: 12,
            costPriceUsd: 9,
            stockQty: 2,
          ),
          ProductModel(
            id: 'demo-2',
            name: 'ទឹកដោះគោខាប់ ៣៨០ក្រ',
            sku: 'SKU-019',
            category: '',
            sellPriceUsd: 2.5,
            costPriceUsd: 1.6,
            stockQty: 4,
          ),
          ProductModel(
            id: 'demo-3',
            name: 'កាហ្វេឡាតេទឹកកក',
            sku: 'SKU-027',
            category: '',
            sellPriceUsd: 4.5,
            costPriceUsd: 2.2,
            stockQty: 3,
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
            final lowStock = products
                .where((p) => p.stockQty <= p.lowStockThreshold)
                .toList();

            return StreamBuilder<List<OrderModel>>(
              stream: _orderRepo.watchOrders(storeId),
              builder: (context, orderSnap) {
                final orders = orderSnap.data ?? const <OrderModel>[];
                final revenue = orders.fold<double>(
                  0,
                  (sum, o) => sum + o.totalUsd,
                );
                final unpaidCod = orders
                    .where((o) => o.paymentMethod == 'COD' && o.status != 'paid')
                    .length;

                return _buildDashboard(
                  context: context,
                  storeName: store?.name.isNotEmpty == true
                      ? store!.name
                      : 'ហាងរបស់ខ្ញុំ',
                  initials: _initials(_profile?.name ?? ''),
                  exchangeRate: store?.exchangeRate ?? 4100,
                  revenueUsd: revenue,
                  profitUsd: revenue * 0.32,
                  orderCount: orders.length,
                  unpaidCodCount: unpaidCod,
                  lowStockProducts: lowStock,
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
    required double revenueUsd,
    required double profitUsd,
    required int orderCount,
    required int unpaidCodCount,
    required List<ProductModel> lowStockProducts,
  }) {
    final theme = Theme.of(context);
    final profitPct = revenueUsd > 0
        ? '${((profitUsd / revenueUsd) * 100).toStringAsFixed(1)}%'
        : '0.0%';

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
                        label: 'ម្ចាស់ហាង',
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
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(AppRoutes.ownerSettings),
          ),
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
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: '+ លក់ថ្មី',
                  icon: Icons.add_shopping_cart,
                  onPressed: () => context.push(AppRoutes.ownerCreateOrder),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppButton(
                  label: '+ បន្ថែមស្តុក',
                  variant: AppButtonVariant.secondary,
                  icon: Icons.add_box_outlined,
                  onPressed: () => showStockAdjustModal(context),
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
            childAspectRatio: 1.32,
            children: [
              _KpiCard(
                title: 'ចំណូលប្រចាំខែ',
                icon: Icons.payments_outlined,
                iconColor: AppColors.brandEmeraldDark,
                value: CurrencyFormatter.formatUsd(revenueUsd),
                subtitle: CurrencyFormatter.formatKhrFromUsd(revenueUsd),
              ),
              _KpiCard(
                title: 'ប្រាក់ចំណេញដុល',
                badge: AppBadge(
                  label: profitPct,
                  variant: AppBadgeVariant.success,
                ),
                value: CurrencyFormatter.formatUsd(profitUsd),
                subtitle: CurrencyFormatter.formatKhrFromUsd(profitUsd),
              ),
              _KpiCard(
                title: 'ការបញ្ជាទិញសរុប',
                icon: Icons.receipt_long_outlined,
                iconColor: AppColors.warehouseBlue,
                value: '$orderCount',
                subtitle: 'មិនទាន់បង់ប្រាក់ COD: $unpaidCodCount',
                subtitleColor: AppColors.statusUnpaid,
                onTap: () => context.push(AppRoutes.ownerCustomersCod),
              ),
              _KpiCard(
                title: 'ទំនិញជិតអស់ស្តុក',
                icon: Icons.warning_amber_rounded,
                iconColor: AppColors.statusPending,
                value: '${lowStockProducts.length}',
                subtitle: lowStockProducts.isEmpty
                    ? 'ស្តុកគ្រប់គ្រាន់'
                    : 'ត្រូវបំពេញបន្ថែម',
                subtitleColor: lowStockProducts.isEmpty
                    ? AppColors.brandEmeraldDark
                    : AppColors.statusPending,
                onTap: () => context.go(AppRoutes.ownerStock),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('ទំនិញជិតអស់ស្តុក', style: theme.textTheme.titleMedium),
              AppBadge(
                label: '${lowStockProducts.length} មុខ',
                variant: AppBadgeVariant.warning,
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (lowStockProducts.isEmpty)
            AppCard(
              child: Text(
                'មិនទាន់មានទំនិញជិតអស់ស្តុកទេ។ ចុច "+ បន្ថែមស្តុក" ឬទៅកាន់ផ្ទាំង "ស្តុក" ដើម្បីបន្ថែមទំនិញថ្មី។',
                style: theme.textTheme.bodySmall,
              ),
            )
          else
            ...lowStockProducts.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AppCard(
                  onTap: () =>
                      context.push(AppRoutes.ownerProductDetail, extra: item),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.statusPendingTint,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.inventory_2_outlined,
                          color: Color(0xFFB45309),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.name, style: theme.textTheme.titleMedium),
                            Text(
                              '${item.sku} · នៅសល់ ${item.stockQty}',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () => showStockAdjustModal(
                          context,
                          productId: item.id,
                        ),
                        child: const Text('+ បញ្ចូលស្តុក'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: AppCard(
                  onTap: () => context.push(AppRoutes.ownerStaff),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.person_add_outlined,
                        color: AppColors.brandEmeraldDark,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'គ្រប់គ្រងបុគ្គលិក',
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
                  onTap: () => showUpgradePlanModal(context),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.workspace_premium_outlined,
                        color: AppColors.statusPending,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'ដំឡើងគម្រោង',
                        style: theme.textTheme.labelLarge,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.title,
    required this.value,
    required this.subtitle,
    this.icon,
    this.iconColor,
    this.badge,
    this.subtitleColor,
    this.onTap,
  });

  final String title;
  final String value;
  final String subtitle;
  final IconData? icon;
  final Color? iconColor;
  final Widget? badge;
  final Color? subtitleColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      padding: const EdgeInsets.all(14),
      onTap: onTap,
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
              if (badge != null)
                badge!
              else if (icon != null)
                Icon(icon, size: 18, color: iconColor),
            ],
          ),
          Text(
            value,
            style: AppTheme.tabular(
              theme.textTheme.headlineMedium,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            subtitle,
            style: AppTheme.tabular(
              theme.textTheme.labelSmall,
              color: subtitleColor ?? theme.colorScheme.onSurfaceVariant,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
