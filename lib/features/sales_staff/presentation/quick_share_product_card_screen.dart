import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/widgets.dart';

class QuickShareProductCardScreen extends StatefulWidget {
  const QuickShareProductCardScreen({super.key});

  @override
  State<QuickShareProductCardScreen> createState() =>
      _QuickShareProductCardScreenState();
}

class _QuickShareProductCardScreenState
    extends State<QuickShareProductCardScreen> {
  bool _showRiel = true;
  bool _showStock = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('ចែករំលែកទំនិញ'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  height: 160,
                  decoration: BoxDecoration(
                    color: AppColors.brandEmeraldTint,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Stack(
                    children: [
                      const Center(
                        child: Icon(
                          Icons.checkroom,
                          size: 72,
                          color: AppColors.brandEmeraldDark,
                        ),
                      ),
                      const Positioned(
                        top: 12,
                        left: 12,
                        child: AppBadge(
                          label: 'មានក្នុងស្តុក',
                          variant: AppBadgeVariant.success,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Text('អាវយឺត Stock Kh', style: theme.textTheme.titleLarge),
                Text('SK-TS01', style: theme.textTheme.labelSmall),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      CurrencyFormatter.formatUsd(12),
                      style: AppTheme.tabular(
                        theme.textTheme.headlineMedium,
                        color: AppColors.brandEmeraldDark,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (_showRiel) ...[
                      const SizedBox(width: 8),
                      Text(
                        '/ ${CurrencyFormatter.formatKhrFromUsd(12)}',
                        style: AppTheme.tabular(theme.textTheme.titleMedium),
                      ),
                    ],
                  ],
                ),
                if (_showStock) ...[
                  const SizedBox(height: 8),
                  Text('ចំនួនស្តុកនៅសល់: 24', style: theme.textTheme.bodySmall),
                ],
                const Divider(height: 22),
                Text(
                  'ហាងសុខា មីនីម៉ាត · Stock Kh',
                  style: theme.textTheme.labelLarge,
                ),
                Text('+855 12 345 678', style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('បង្ហាញតម្លៃជាប្រាក់រៀល (៛)'),
                  value: _showRiel,
                  onChanged: (v) => setState(() => _showRiel = v),
                ),
                const Divider(),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('បង្ហាញចំនួនស្តុកនៅសល់'),
                  value: _showStock,
                  onChanged: (v) => setState(() => _showStock = v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          AppButton(
            label: 'ចែករំលែកទៅ Telegram / Messenger',
            icon: Icons.share_outlined,
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('បានរៀបចំកាតទំនិញសម្រាប់ចែករំលែក'),
                ),
              );
            },
          ),
          const SizedBox(height: 10),
          AppButton(
            label: 'រក្សាទុករូបភាព',
            variant: AppButtonVariant.outline,
            icon: Icons.download_outlined,
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('បានរក្សាទុករូបភាពទំនិញ')),
              );
            },
          ),
        ],
      ),
    );
  }
}
