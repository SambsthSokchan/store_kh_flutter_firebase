import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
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
  int _tabIndex = 0;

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
                  Text('ហាងសុខា មីនីម៉ាត', style: theme.textTheme.titleMedium),
                  Row(
                    children: [
                      const AppBadge(
                        label: 'បុគ្គលិកលក់',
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
                  'បល',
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
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tabIndex,
        onTap: (i) {
          if (i == 1) {
            context.push(AppRoutes.salesStaffShareProduct);
            return;
          }
          if (i == 2) {
            context.push(AppRoutes.ownerCustomersCod);
            return;
          }
          setState(() => _tabIndex = i);
        },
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
      body: _tabIndex == 3
          ? Center(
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
            )
          : ListView(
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
                              '8',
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
                              '3',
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
                    Text(
                      'ការបញ្ជាទិញថ្មីៗ',
                      style: theme.textTheme.titleMedium,
                    ),
                    Text('ថ្ងៃនេះ', style: theme.textTheme.labelSmall),
                  ],
                ),
                const SizedBox(height: 10),
                ...[
                  (
                    '#INV-2604 · សុភ័ក្រ្ត',
                    25.50,
                    'KHQR',
                    'បានបង់',
                    AppBadgeVariant.success,
                    AppRoutes.ownerDigitalReceipt,
                  ),
                  (
                    '#INV-2602 · កញ្ញា',
                    18.00,
                    'COD',
                    'មិនទាន់បង់',
                    AppBadgeVariant.error,
                    AppRoutes.salesStaffCustomer,
                  ),
                  (
                    '#INV-2601 · វិបុល',
                    12.00,
                    'សាច់ប្រាក់',
                    'បានបង់',
                    AppBadgeVariant.success,
                    AppRoutes.ownerDigitalReceipt,
                  ),
                ].map(
                  (o) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: AppCard(
                      onTap: () => context.push(o.$6),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(o.$1, style: theme.textTheme.titleMedium),
                                const SizedBox(height: 4),
                                Text(
                                  '${CurrencyFormatter.formatUsd(o.$2)} · ${CurrencyFormatter.formatKhrFromUsd(o.$2)} (${o.$3})',
                                  style: AppTheme.tabular(
                                    theme.textTheme.bodySmall,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          AppBadge(label: o.$4, variant: o.$5),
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
