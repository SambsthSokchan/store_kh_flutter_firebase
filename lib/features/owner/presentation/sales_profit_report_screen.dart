import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/widgets.dart';
import 'modals/telegram_report_modal.dart';

class SalesProfitReportScreen extends StatelessWidget {
  const SalesProfitReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('របាយការណ៍លក់ និងចំណេញ'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text('\$1 = 4,100 ៛', style: theme.textTheme.labelSmall),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Align(
            alignment: Alignment.centerLeft,
            child: AppBadge(
              label: 'ខែធ្នូ ២០២៦ · ម្ចាស់ហាងប៉ុណ្ណោះ',
              variant: AppBadgeVariant.success,
              icon: Icons.lock_outline,
            ),
          ),
          const SizedBox(height: 14),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.35,
            children: [
              _ReportStatCard(
                label: 'ចំណូលដុល',
                usd: 4820.00,
                color: AppColors.lightOnBackground,
              ),
              _ReportStatCard(
                label: 'ថ្លៃដើមទំនិញ',
                usd: 3277.60,
                color: AppColors.lightOnSurfaceVariant,
              ),
              _ReportStatCard(
                label: 'ប្រាក់ចំណេញសុទ្ធ',
                usd: 1542.40,
                color: AppColors.brandEmeraldDark,
              ),
              _ReportStatCard(
                label: 'ប្រាក់ COD រង់ចាំទទួល',
                usd: 85.00,
                color: AppColors.statusUnpaid,
              ),
            ],
          ),
          const SizedBox(height: 16),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('សមាមាត្រវិធីទូទាត់', style: theme.textTheme.titleMedium),
                const SizedBox(height: 12),
                _ProgressRow(
                  label: 'សាច់ប្រាក់',
                  percent: 0.45,
                  color: AppColors.brandEmerald,
                ),
                const SizedBox(height: 10),
                _ProgressRow(
                  label: 'KHQR',
                  percent: 0.35,
                  color: AppColors.warehouseBlue,
                ),
                const SizedBox(height: 10),
                _ProgressRow(
                  label: 'COD',
                  percent: 0.20,
                  color: AppColors.statusPending,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('ទំនិញលក់ដាច់ជាងគេ', style: theme.textTheme.titleMedium),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '១. អាវយឺត Stock Kh',
                      style: theme.textTheme.bodyLarge,
                    ),
                    Text(
                      '94 ចំនួន · \$1,128',
                      style: AppTheme.tabular(theme.textTheme.labelLarge),
                    ),
                  ],
                ),
                const Divider(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '២. អង្ករផ្កាម្លិះ ៥គក',
                      style: theme.textTheme.bodyLarge,
                    ),
                    Text(
                      '62 ចំនួន · \$744',
                      style: AppTheme.tabular(theme.textTheme.labelLarge),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          AppButton(
            label: 'ផ្ញើរបាយការណ៍ទៅ Telegram',
            icon: Icons.send_outlined,
            onPressed: () => showTelegramReportModal(context),
          ),
        ],
      ),
    );
  }
}

class _ReportStatCard extends StatelessWidget {
  const _ReportStatCard({
    required this.label,
    required this.usd,
    required this.color,
  });

  final String label;
  final double usd;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: theme.textTheme.labelMedium),
          Text(
            CurrencyFormatter.formatUsd(usd),
            style: AppTheme.tabular(
              theme.textTheme.titleLarge,
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            CurrencyFormatter.formatKhrFromUsd(usd),
            style: AppTheme.tabular(theme.textTheme.labelSmall),
          ),
        ],
      ),
    );
  }
}

class _ProgressRow extends StatelessWidget {
  const _ProgressRow({
    required this.label,
    required this.percent,
    required this.color,
  });

  final String label;
  final double percent;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: theme.textTheme.bodyMedium),
            Text(
              '${(percent * 100).round()}%',
              style: AppTheme.tabular(theme.textTheme.labelLarge),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(9999),
          child: LinearProgressIndicator(
            value: percent,
            minHeight: 8,
            backgroundColor: AppColors.lightSurfaceVariant,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}
