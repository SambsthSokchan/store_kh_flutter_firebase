import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/widgets.dart';

class CustomerProfileHistoryScreen extends StatelessWidget {
  const CustomerProfileHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('ព័ត៌មានអតិថិជន'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const CircleAvatar(
                      radius: 26,
                      backgroundColor: AppColors.brandEmeraldTint,
                      child: Text(
                        'កញ',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.brandEmeraldDark,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('កញ្ញា', style: theme.textTheme.titleLarge),
                          Text(
                            '+855 98 441 220',
                            style: theme.textTheme.bodySmall,
                          ),
                          Text(
                            'ភ្នំពេញ, ខណ្ឌសែនសុខ',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: 'ទូរស័ព្ទ',
                        icon: Icons.call_outlined,
                        variant: AppButtonVariant.outline,
                        height: 40,
                        onPressed: () {},
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: AppButton(
                        label: 'Telegram',
                        icon: Icons.send_outlined,
                        variant: AppButtonVariant.secondary,
                        height: 40,
                        onPressed: () {},
                      ),
                    ),
                  ],
                ),
                const Divider(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'ការបញ្ជាទិញសរុប: 6',
                      style: theme.textTheme.labelLarge,
                    ),
                    Text(
                      'ប្រាក់ COD ជំពាក់: \$18.00 / 73,800 ៛',
                      style: AppTheme.tabular(
                        theme.textTheme.labelMedium,
                        color: AppColors.statusUnpaid,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text('ប្រវត្តិការបញ្ជាទិញ', style: theme.textTheme.titleMedium),
          const SizedBox(height: 10),
          ...[
            (
              '#INV-2602',
              '០៧ ធ្នូ ២០២៦ · ៤ មុខ',
              'មិនទាន់បង់ប្រាក់ COD',
              AppBadgeVariant.error,
              18.00,
            ),
            (
              '#INV-2594',
              '០៣ ធ្នូ ២០២៦ · ២ មុខ',
              'បានបង់ប្រាក់',
              AppBadgeVariant.success,
              24.00,
            ),
            (
              '#INV-2580',
              '២៨ វិច្ឆិកា ២០២៦ · ១ មុខ',
              'បានបង់ប្រាក់',
              AppBadgeVariant.success,
              12.00,
            ),
          ].map(
            (o) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                onTap: () => context.push(AppRoutes.ownerDigitalReceipt),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(o.$1, style: theme.textTheme.titleMedium),
                          Text(o.$2, style: theme.textTheme.bodySmall),
                          const SizedBox(height: 6),
                          AppBadge(label: o.$3, variant: o.$4),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          CurrencyFormatter.formatUsd(o.$5),
                          style: AppTheme.tabular(
                            theme.textTheme.titleMedium,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          CurrencyFormatter.formatKhrFromUsd(o.$5),
                          style: AppTheme.tabular(theme.textTheme.labelSmall),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          AppButton(
            label: '+ បង្កើតការលក់សម្រាប់អតិថិជននេះ',
            icon: Icons.add_shopping_cart,
            onPressed: () => context.push(AppRoutes.ownerCreateOrder),
          ),
        ],
      ),
    );
  }
}
