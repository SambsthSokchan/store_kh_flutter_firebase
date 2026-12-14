import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/widgets.dart';
import 'modals/verify_customer_slip_modal.dart';
import 'modals/void_order_modal.dart';

class OrderDetailsPackingScreen extends StatelessWidget {
  const OrderDetailsPackingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('#INV-2602'),
        actions: [
          IconButton(
            icon: const Icon(Icons.receipt_outlined),
            onPressed: () => context.push(AppRoutes.ownerDigitalReceipt),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: const [
              AppBadge(
                label: 'មិនទាន់បង់ប្រាក់ COD',
                variant: AppBadgeVariant.error,
              ),
              AppBadge(label: 'វេចខ្ចប់រួច', variant: AppBadgeVariant.info),
            ],
          ),
          const SizedBox(height: 14),
          AppCard(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('កញ្ញា', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(
                        '098 441 220 · ទួលគោក, ភ្នំពេញ',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                AppButton(
                  label: 'ទូរស័ព្ទ',
                  icon: Icons.call_outlined,
                  variant: AppButtonVariant.secondary,
                  isFullWidth: false,
                  height: 40,
                  onPressed: () {},
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('បញ្ជីទំនិញ', style: theme.textTheme.titleMedium),
                const SizedBox(height: 10),
                _LineItemRow(
                  name: 'អង្ករផ្កាម្លិះ ៥គក',
                  qty: '1 × \$12.00',
                  total: '\$12.00',
                ),
                const Divider(height: 18),
                _LineItemRow(
                  name: 'ទឹកដោះគោខាប់ ៣៨០ក្រ',
                  qty: '3 × \$2.50',
                  total: '\$7.50',
                ),
                const Divider(height: 18),
                _SummaryRow(label: 'បញ្ចុះតម្លៃ', value: '-\$1.50'),
                const SizedBox(height: 6),
                _SummaryRow(label: 'ថ្លៃដឹកជញ្ជូន', value: '\$0.00'),
                const Divider(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('សរុប', style: theme.textTheme.titleMedium),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          CurrencyFormatter.formatUsd(18),
                          style: AppTheme.tabular(
                            theme.textTheme.titleLarge,
                            color: AppColors.brandEmeraldDark,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          CurrencyFormatter.formatKhrFromUsd(18),
                          style: AppTheme.tabular(theme.textTheme.bodySmall),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            child: Row(
              children: [
                const Icon(
                  Icons.image_outlined,
                  color: AppColors.warehouseBlue,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'បង្កាន់ដៃវេរប្រាក់',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      const AppBadge(
                        label: 'ត្រូវការផ្ទៀងផ្ទាត់',
                        variant: AppBadgeVariant.warning,
                      ),
                    ],
                  ),
                ),
                AppButton(
                  label: 'មើលរូប',
                  variant: AppButtonVariant.outline,
                  isFullWidth: false,
                  height: 40,
                  onPressed: () => showVerifyCustomerSlipModal(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          AppButton(
            label: 'សម្គាល់ថាបានបង់ប្រាក់',
            icon: Icons.check_circle_outline,
            onPressed: () => showVerifyCustomerSlipModal(context),
          ),
          const SizedBox(height: 10),
          AppButton(
            label: 'បោះបង់ការបញ្ជាទិញ',
            variant: AppButtonVariant.danger,
            icon: Icons.cancel_outlined,
            onPressed: () =>
                showVoidOrderModal(context, orderCode: '#INV-2602'),
          ),
        ],
      ),
    );
  }
}

class _LineItemRow extends StatelessWidget {
  const _LineItemRow({
    required this.name,
    required this.qty,
    required this.total,
  });

  final String name;
  final String qty;
  final String total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: theme.textTheme.bodyLarge),
              Text(qty, style: AppTheme.tabular(theme.textTheme.bodySmall)),
            ],
          ),
        ),
        Text(
          total,
          style: AppTheme.tabular(
            theme.textTheme.titleMedium,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: theme.textTheme.bodyMedium),
        Text(value, style: AppTheme.tabular(theme.textTheme.bodyMedium)),
      ],
    );
  }
}
