import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/widgets.dart';
import 'modals/stock_adjust_modal.dart';
import 'modals/upgrade_plan_modal.dart';

class OwnerDashboardScreen extends StatelessWidget {
  const OwnerDashboardScreen({super.key});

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
                    'ហាងសុខា មីនីម៉ាត',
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
                      Text('\$1 = 4,100 ៛', style: theme.textTheme.labelSmall),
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
              child: const CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.brandEmeraldTint,
                child: Text(
                  'សខ',
                  style: TextStyle(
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
                value: CurrencyFormatter.formatUsd(4820),
                subtitle: CurrencyFormatter.formatKhrFromUsd(4820),
              ),
              _KpiCard(
                title: 'ប្រាក់ចំណេញដុល',
                badge: const AppBadge(
                  label: '32.0%',
                  variant: AppBadgeVariant.success,
                ),
                value: CurrencyFormatter.formatUsd(1542.40),
                subtitle: CurrencyFormatter.formatKhrFromUsd(1542.40),
              ),
              _KpiCard(
                title: 'ការបញ្ជាទិញសរុប',
                icon: Icons.receipt_long_outlined,
                iconColor: AppColors.warehouseBlue,
                value: '184',
                subtitle: 'មិនទាន់បង់ប្រាក់ COD: 4',
                subtitleColor: AppColors.statusUnpaid,
                onTap: () => context.push(AppRoutes.ownerCustomersCod),
              ),
              _KpiCard(
                title: 'ទំនិញជិតអស់ស្តុក',
                icon: Icons.warning_amber_rounded,
                iconColor: AppColors.statusPending,
                value: '3',
                subtitle: 'ត្រូវបំពេញបន្ថែម',
                subtitleColor: AppColors.statusPending,
                onTap: () => context.go(AppRoutes.ownerStock),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('ទំនិញជិតអស់ស្តុក', style: theme.textTheme.titleMedium),
              const AppBadge(label: '3 មុខ', variant: AppBadgeVariant.warning),
            ],
          ),
          const SizedBox(height: 10),
          ...[
            ('អង្ករផ្កាម្លិះ ៥គក', 'SKU-004 · នៅសល់ ២ ថង់'),
            ('ទឹកដោះគោខាប់ ៣៨០ក្រ', 'SKU-019 · នៅសល់ ៤ កំប៉ុង'),
            ('កាហ្វេឡាតេទឹកកក', 'SKU-027 · នៅសល់ ៣ ប្រអប់'),
          ].map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                onTap: () => context.push(AppRoutes.ownerProductDetail),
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
                          Text(item.$1, style: theme.textTheme.titleMedium),
                          Text(item.$2, style: theme.textTheme.bodySmall),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () => showStockAdjustModal(context),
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
