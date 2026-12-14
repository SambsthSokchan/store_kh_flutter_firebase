import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/widgets.dart';
import 'modals/stock_adjust_modal.dart';

class ProductDetailLedgerScreen extends StatelessWidget {
  const ProductDetailLedgerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('លម្អិតទំនិញ'),
        actions: [
          const Center(
            child: AppBadge(label: 'SK-TS01', variant: AppBadgeVariant.neutral),
          ),
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: () => context.push(AppRoutes.salesStaffShareProduct),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'អាវយឺត Stock Kh កប្បាស',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  'SKU: SK-TS01 · ប្រភេទ: សម្លៀកបំពាក់',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                const AppBadge(
                  label: 'ស្តុកបច្ចុប្បន្ន: 24',
                  variant: AppBadgeVariant.success,
                  showDot: true,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.brandEmeraldTint,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('តម្លៃលក់', style: theme.textTheme.labelSmall),
                            const SizedBox(height: 4),
                            Text(
                              CurrencyFormatter.formatUsd(12),
                              style: AppTheme.tabular(
                                theme.textTheme.titleLarge,
                                color: AppColors.brandEmeraldDark,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              CurrencyFormatter.formatKhrFromUsd(12),
                              style: AppTheme.tabular(
                                theme.textTheme.bodySmall,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.lightSurfaceVariant,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  'តម្លៃដើម',
                                  style: theme.textTheme.labelSmall,
                                ),
                                const SizedBox(width: 4),
                                const Icon(Icons.lock_outline, size: 12),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              CurrencyFormatter.formatUsd(6.5),
                              style: AppTheme.tabular(
                                theme.textTheme.titleLarge,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              'សម្រាប់តែម្ចាស់ហាង (${CurrencyFormatter.formatKhrFromUsd(6.5)})',
                              style: AppTheme.tabular(
                                theme.textTheme.labelSmall,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: '+ បញ្ចូលស្តុក',
                        onPressed: () => showStockAdjustModal(context),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: AppButton(
                        label: '- កែតម្រូវ / ខូចខាត',
                        variant: AppButtonVariant.outline,
                        onPressed: () => showStockAdjustModal(context),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text('ប្រវត្តិចលនាស្តុក', style: theme.textTheme.titleMedium),
          const SizedBox(height: 10),
          ...[
            (
              'លក់ចេញ (#INV-2605)',
              'ដោយ: ម្ចាស់ហាង · ថ្ងៃនេះ ១៤:២៥',
              '-2',
              AppColors.statusUnpaid,
            ),
            (
              'បញ្ចូលស្តុកថ្មី',
              'ដោយ: អ្នកគ្រប់គ្រងស្តុក · ម្សិលមិញ ០៩:១០',
              '+20',
              AppColors.brandEmeraldDark,
            ),
            (
              'ទំនិញខូច',
              'ដោយ: ម្ចាស់ហាង · ០៥ ធ្នូ ២០២៦',
              '-1',
              AppColors.statusPending,
            ),
          ].map(
            (entry) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(entry.$1, style: theme.textTheme.titleMedium),
                          const SizedBox(height: 2),
                          Text(entry.$2, style: theme.textTheme.bodySmall),
                        ],
                      ),
                    ),
                    Text(
                      entry.$3,
                      style: AppTheme.tabular(
                        theme.textTheme.titleLarge,
                        color: entry.$4,
                        fontWeight: FontWeight.w700,
                      ),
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
