import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/widgets.dart';
import '../../sales_staff/presentation/modals/quick_add_customer_modal.dart';

class CustomersUnpaidCodScreen extends StatefulWidget {
  const CustomersUnpaidCodScreen({super.key});

  @override
  State<CustomersUnpaidCodScreen> createState() =>
      _CustomersUnpaidCodScreenState();
}

class _CustomersUnpaidCodScreenState extends State<CustomersUnpaidCodScreen> {
  String _tab = 'cod';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('អតិថិជន និង COD'),
        actions: [
          TextButton.icon(
            onPressed: () => showQuickAddCustomerModal(context),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('+ បន្ថែមអតិថិជន'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              ChoiceChip(
                label: const Text('ទាំងអស់'),
                selected: _tab == 'all',
                onSelected: (_) => setState(() => _tab = 'all'),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('មិនទាន់បង់ប្រាក់ / COD (4)'),
                selected: _tab == 'cod',
                onSelected: (_) => setState(() => _tab = 'cod'),
              ),
            ],
          ),
          const SizedBox(height: 14),
          AppCard(
            backgroundColor: AppColors.statusUnpaidTint,
            borderColor: AppColors.statusUnpaid.withValues(alpha: 0.3),
            child: Row(
              children: [
                const Icon(
                  Icons.account_balance_wallet_outlined,
                  color: AppColors.statusUnpaid,
                  size: 32,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ប្រាក់ COD រង់ចាំទទួលសរុប',
                        style: theme.textTheme.labelMedium,
                      ),
                      Text(
                        '${CurrencyFormatter.formatUsd(85)} / ${CurrencyFormatter.formatKhrFromUsd(85)}',
                        style: AppTheme.tabular(
                          theme.textTheme.titleLarge,
                          color: AppColors.statusUnpaid,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '(អតិថិជន 4 នាក់)',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          ...[
            ('កញ្ញា', '098 441 220 · #INV-2602', 18.00),
            ('បូរ៉ា', '017 332 109 · #INV-2598', 32.00),
            ('សុខុន', '012 990 112 · #INV-2595', 20.00),
            ('ដារ៉ា', '089 551 774 · #INV-2591', 15.00),
          ].map(
            (c) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                onTap: () => context.push(AppRoutes.salesStaffCustomer),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(c.$1, style: theme.textTheme.titleMedium),
                            Text(c.$2, style: theme.textTheme.bodySmall),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              CurrencyFormatter.formatUsd(c.$3),
                              style: AppTheme.tabular(
                                theme.textTheme.titleMedium,
                                color: AppColors.statusUnpaid,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              CurrencyFormatter.formatKhrFromUsd(c.$3),
                              style: AppTheme.tabular(
                                theme.textTheme.labelSmall,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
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
