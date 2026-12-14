import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/widgets.dart';
import 'modals/confirm_handover_modal.dart';

class DailyShiftHandoverScreen extends StatefulWidget {
  const DailyShiftHandoverScreen({super.key});

  @override
  State<DailyShiftHandoverScreen> createState() =>
      _DailyShiftHandoverScreenState();
}

class _DailyShiftHandoverScreenState extends State<DailyShiftHandoverScreen> {
  final _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('សង្ខេបប្រាក់លក់ប្រចាំថ្ងៃ'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text('០៧ ធ្នូ ២០២៦', style: theme.textTheme.labelSmall),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard(
            child: Row(
              children: [
                const CircleAvatar(
                  backgroundColor: AppColors.brandEmeraldTint,
                  child: Text(
                    'សភ',
                    style: TextStyle(
                      color: AppColors.brandEmeraldDark,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('សុភា លី', style: theme.textTheme.titleMedium),
                      Text('បុគ្គលិកលក់', style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
                const AppBadge(
                  label: '8 ការបញ្ជាទិញ',
                  variant: AppBadgeVariant.success,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            backgroundColor: AppColors.brandEmeraldTint,
            borderColor: AppColors.brandEmerald.withValues(alpha: 0.35),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'ប្រាក់សាច់ត្រូវប្រគល់ជូនម្ចាស់ហាង',
                      style: theme.textTheme.labelLarge,
                    ),
                    const Icon(
                      Icons.payments_outlined,
                      color: AppColors.brandEmeraldDark,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  CurrencyFormatter.formatUsd(64),
                  style: AppTheme.tabular(
                    theme.textTheme.headlineLarge,
                    color: AppColors.brandEmeraldDark,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  CurrencyFormatter.formatKhrFromUsd(64),
                  style: AppTheme.tabular(theme.textTheme.titleMedium),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text('បែងចែកតាមវិធីទូទាត់', style: theme.textTheme.titleMedium),
          const SizedBox(height: 10),
          ...[
            ('សាច់ប្រាក់ (Cash)', '4 ការបញ្ជាទិញ', 64.00),
            ('KHQR (បានបង់)', '3 ការបញ្ជាទិញ', 48.50),
            ('COD (រង់ចាំទទួល)', '1 ការបញ្ជាទិញ', 18.00),
          ].map(
            (b) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(b.$1, style: theme.textTheme.titleMedium),
                        Text(b.$2, style: theme.textTheme.bodySmall),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          CurrencyFormatter.formatUsd(b.$3),
                          style: AppTheme.tabular(
                            theme.textTheme.titleMedium,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          CurrencyFormatter.formatKhrFromUsd(b.$3),
                          style: AppTheme.tabular(theme.textTheme.labelSmall),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          AppInputField(
            label: 'កំណត់ចំណាំ (ស្រេចចិត្ត)',
            hintText: 'ឧ. ប្រាក់អាប់នៅសល់ក្នុងប្រអប់...',
            controller: _noteController,
            maxLines: 2,
          ),
          const SizedBox(height: 18),
          AppButton(
            label: 'បញ្ជាក់ការប្រគល់ប្រាក់',
            icon: Icons.check_circle_outline,
            onPressed: () => showConfirmHandoverModal(context),
          ),
        ],
      ),
    );
  }
}
