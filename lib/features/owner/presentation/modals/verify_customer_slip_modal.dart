import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/widgets.dart';

Future<void> showVerifyCustomerSlipModal(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _VerifyCustomerSlipModalBody(),
  );
}

class _VerifyCustomerSlipModalBody extends StatelessWidget {
  const _VerifyCustomerSlipModalBody();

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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'ផ្ទៀងផ្ទាត់បង្កាន់ដៃផ្ទេរប្រាក់',
                style: theme.textTheme.titleLarge,
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            height: 150,
            decoration: BoxDecoration(
              color: AppColors.lightSurfaceVariant,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: theme.colorScheme.outline),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.receipt_long,
                  size: 48,
                  color: AppColors.warehouseBlue,
                ),
                const SizedBox(height: 8),
                Text('Transfer_receipt.jpg', style: theme.textTheme.labelLarge),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('ទឹកប្រាក់ត្រូវបង់', style: theme.textTheme.bodySmall),
                    Text(
                      '\$18.00 / 73,800 ៛',
                      style: theme.textTheme.titleMedium,
                    ),
                  ],
                ),
                const Divider(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('វិធីទូទាត់', style: theme.textTheme.bodySmall),
                    Text('KHQR (ABA)', style: theme.textTheme.labelLarge),
                  ],
                ),
                const Divider(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'ស្ថានភាពបច្ចុប្បន្ន',
                      style: theme.textTheme.bodySmall,
                    ),
                    const AppBadge(
                      label: 'ត្រូវការផ្ទៀងផ្ទាត់',
                      variant: AppBadgeVariant.warning,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          AppButton(
            label: 'បញ្ជាក់ និងសម្គាល់ថាបានបង់ប្រាក់',
            icon: Icons.verified_outlined,
            onPressed: () {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('បានសម្គាល់ថាបានបង់ប្រាក់')),
              );
            },
          ),
          const SizedBox(height: 10),
          AppButton(
            label: 'បដិសេធបង្កាន់ដៃ',
            variant: AppButtonVariant.danger,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
