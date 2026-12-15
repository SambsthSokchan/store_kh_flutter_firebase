import 'package:material_ui/material_ui.dart';

import '../../../../core/services/firebase/firestore_repositories.dart';
import '../../../../core/services/firebase/session_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/widgets.dart';

Future<void> showConfirmHandoverModal(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _ConfirmHandoverModalBody(),
  );
}

class _ConfirmHandoverModalBody extends StatelessWidget {
  const _ConfirmHandoverModalBody();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.check_circle_outline,
                color: AppColors.brandEmeraldDark,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'បញ្ជាក់ការប្រគល់ប្រាក់ប្រចាំថ្ងៃ',
                  style: theme.textTheme.titleLarge,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              children: [
                _RowItem(label: 'បុគ្គលិកលក់', value: 'សុខ ដារ៉ា'),
                const Divider(height: 16),
                _RowItem(
                  label: 'ប្រាក់សាច់ត្រូវប្រគល់ (Cash)',
                  value:
                      '${CurrencyFormatter.formatUsd(64)} / ${CurrencyFormatter.formatKhrFromUsd(64)}',
                  valueColor: AppColors.brandEmeraldDark,
                ),
                const Divider(height: 16),
                _RowItem(
                  label: 'KHQR & COD (មិនមែនសាច់ប្រាក់)',
                  value: CurrencyFormatter.formatUsd(66.5),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            backgroundColor: AppColors.brandEmeraldTint,
            borderColor: Colors.transparent,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.verified_user_outlined,
                      size: 18,
                      color: AppColors.brandEmeraldDark,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'ប្រគល់ជូន: ម្ចាស់ហាង (Owner)',
                      style: theme.textTheme.labelLarge,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'របាយការណ៍វេនលក់នេះនឹងផ្ញើទៅម្ចាស់ហាងដើម្បីបញ្ជាក់ទទួល',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          AppButton(
            label: 'បញ្ជាក់ និងផ្ញើជូនម្ចាស់ហាង',
            onPressed: () async {
              final session = SessionService();
              final storeId = await session.getStoreId();
              if (storeId != null && session.isFirebaseReady) {
                await OperationsRepository().submitShiftHandover(
                  storeId: storeId,
                  staffUid: session.currentUid ?? '',
                  cashUsd: 64.0,
                  khqrUsd: 48.5,
                  codUsd: 18.0,
                );
              }
              if (!context.mounted) return;
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('បានផ្ញើរបាយការណ៍ប្រគល់ប្រាក់ជូនម្ចាស់ហាង'),
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          AppButton(
            label: 'បោះបង់',
            variant: AppButtonVariant.outline,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}

class _RowItem extends StatelessWidget {
  const _RowItem({required this.label, required this.value, this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
        Text(
          value,
          style: AppTheme.tabular(
            theme.textTheme.labelLarge,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
