import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/widgets.dart';
import 'modals/report_damaged_modal.dart';

class CodReturnRestockScreen extends StatefulWidget {
  const CodReturnRestockScreen({super.key});

  @override
  State<CodReturnRestockScreen> createState() => _CodReturnRestockScreenState();
}

class _CodReturnRestockScreenState extends State<CodReturnRestockScreen> {
  String _tab = 'pending';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('ទំនិញត្រឡប់មកវិញ (COD)')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              ChoiceChip(
                label: const Text('រង់ចាំទទួល (3)'),
                selected: _tab == 'pending',
                onSelected: (_) => setState(() => _tab = 'pending'),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('បានដោះស្រាយ (8)'),
                selected: _tab == 'resolved',
                onSelected: (_) => setState(() => _tab = 'resolved'),
              ),
            ],
          ),
          const SizedBox(height: 14),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '#INV-2598 · បូរ៉ា',
                      style: theme.textTheme.titleMedium,
                    ),
                    const AppBadge(
                      label: 'COD បរាជ័យ / បោះបង់',
                      variant: AppBadgeVariant.error,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'តម្លៃ: *** (លាក់សម្រាប់អ្នកគ្រប់គ្រងស្តុក)',
                  style: theme.textTheme.bodySmall,
                ),
                const Divider(height: 18),
                Text(
                  'អាវយឺត Stock Kh (SK-TS01)  × 2 (***)',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  'កាហ្វេឡាតេទឹកកក (SKU-027)  × 1 (***)',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: 'ដាក់ចូលស្តុកវិញ',
                        height: 42,
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('បានដាក់ទំនិញចូលស្តុកវិញ'),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: AppButton(
                        label: 'សម្គាល់ថាខូចខាត',
                        variant: AppButtonVariant.danger,
                        height: 42,
                        onPressed: () => showReportDamagedModal(
                          context,
                          orderCode: '#INV-2598',
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '#INV-2594 · សុភី',
                      style: theme.textTheme.titleMedium,
                    ),
                    const AppBadge(
                      label: 'COD បរាជ័យ / បោះបង់',
                      variant: AppBadgeVariant.error,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'តម្លៃ: *** (លាក់សម្រាប់អ្នកគ្រប់គ្រងស្តុក)',
                  style: theme.textTheme.bodySmall,
                ),
                const Divider(height: 18),
                Text(
                  'អង្ករផ្កាម្លិះ ៥គក (SKU-004)  × 3 (***)',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: 'ដាក់ចូលស្តុកវិញ',
                        height: 42,
                        onPressed: () {},
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: AppButton(
                        label: 'សម្គាល់ថាខូចខាត',
                        variant: AppButtonVariant.danger,
                        height: 42,
                        onPressed: () => showReportDamagedModal(
                          context,
                          orderCode: '#INV-2594',
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
