import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/widgets.dart';

class DigitalEReceiptScreen extends StatelessWidget {
  const DigitalEReceiptScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('វិក្កយបត្រអេឡិចត្រូនិក'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.brandEmerald,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      'S',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 22,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'ហាងសុខា មីនីម៉ាត',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge,
                ),
                Text(
                  'វិក្កយបត្រ #INV-2605 · ០៧ ធ្នូ ២០២៦, ១៤:២៥',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 10),
                const Center(
                  child: AppBadge(
                    label: 'KHQR (បានបង់ប្រាក់)',
                    variant: AppBadgeVariant.success,
                    icon: Icons.verified_outlined,
                  ),
                ),
                const Divider(height: 24),
                Text('អតិថិជន', style: theme.textTheme.labelSmall),
                Text(
                  'សុភ័ក្រ្ត (012 778 990)',
                  style: theme.textTheme.titleMedium,
                ),
                const Divider(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'អាវយឺត Stock Kh',
                          style: theme.textTheme.bodyLarge,
                        ),
                        Text(
                          '2 × \$12.00',
                          style: AppTheme.tabular(theme.textTheme.bodySmall),
                        ),
                      ],
                    ),
                    Text(
                      '\$24.00',
                      style: AppTheme.tabular(theme.textTheme.titleMedium),
                    ),
                  ],
                ),
                const Divider(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('សរុបរង', style: theme.textTheme.bodyMedium),
                    Text(
                      '\$24.00',
                      style: AppTheme.tabular(theme.textTheme.bodyMedium),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('ថ្លៃដឹកជញ្ជូន', style: theme.textTheme.bodyMedium),
                    Text(
                      '\$1.50',
                      style: AppTheme.tabular(theme.textTheme.bodyMedium),
                    ),
                  ],
                ),
                const Divider(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('សរុបត្រូវបង់', style: theme.textTheme.titleMedium),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          CurrencyFormatter.formatUsd(25.50),
                          style: AppTheme.tabular(
                            theme.textTheme.headlineMedium,
                            color: AppColors.brandEmeraldDark,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          CurrencyFormatter.formatKhrFromUsd(25.50),
                          style: AppTheme.tabular(theme.textTheme.bodySmall),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          AppButton(
            label: 'ចែករំលែកវិក្កយបត្រ',
            icon: Icons.share_outlined,
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('បានចម្លងតំណភ្ជាប់វិក្កយបត្រ')),
              );
            },
          ),
          const SizedBox(height: 10),
          AppButton(
            label: 'ត្រឡប់ទៅទំព័រដើម',
            variant: AppButtonVariant.outline,
            onPressed: () => context.go(AppRoutes.ownerDashboard),
          ),
        ],
      ),
    );
  }
}
