import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../owner/presentation/modals/stock_adjust_modal.dart';

class StockKeeperDashboardScreen extends StatelessWidget {
  const StockKeeperDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
                  Text('ហាងសុខា មីនីម៉ាត', style: theme.textTheme.titleMedium),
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
              child: const CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.warehouseBlueTint,
                child: Text(
                  'វស',
                  style: TextStyle(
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
                value: '42',
                subtitle: 'តម្លៃសរុប: ***',
              ),
              _WarehouseKpiCard(
                title: 'ចំនួនស្តុកសរុប',
                icon: Icons.warehouse_outlined,
                value: '380',
                subtitle: 'ឯកតាក្នុងឃ្លាំង',
              ),
              _WarehouseKpiCard(
                title: 'ស្តុកតិច',
                icon: Icons.warning_amber_rounded,
                iconColor: AppColors.statusPending,
                value: '3',
                subtitle: 'ត្រូវបំពេញ',
              ),
              _WarehouseKpiCard(
                title: 'រង់ចាំខ្ចប់',
                icon: Icons.local_shipping_outlined,
                iconColor: AppColors.warehouseBlue,
                value: '4',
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
              const AppBadge(label: '4 កញ្ចប់', variant: AppBadgeVariant.info),
            ],
          ),
          const SizedBox(height: 10),
          ...[
            ('#INV-2602 · ៣ មុខ', 'តម្លៃសរុប: *** · ចាត់ចែងដោយឃ្លាំង'),
            ('#INV-2603 · ២ មុខ', 'តម្លៃសរុប: *** · ដឹកជញ្ជូនភ្នំពេញ'),
          ].map(
            (p) => Padding(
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
                          Text(p.$1, style: theme.textTheme.titleMedium),
                          Text(p.$2, style: theme.textTheme.bodySmall),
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
