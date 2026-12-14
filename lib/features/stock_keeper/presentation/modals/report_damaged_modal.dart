import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/widgets.dart';

Future<void> showReportDamagedModal(
  BuildContext context, {
  String orderCode = '#INV-2598',
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _ReportDamagedModalBody(orderCode: orderCode),
  );
}

class _ReportDamagedModalBody extends StatefulWidget {
  const _ReportDamagedModalBody({required this.orderCode});

  final String orderCode;

  @override
  State<_ReportDamagedModalBody> createState() =>
      _ReportDamagedModalBodyState();
}

class _ReportDamagedModalBodyState extends State<_ReportDamagedModalBody> {
  String _reason = 'ខូចពេលដឹកជញ្ជូន';

  static const _reasons = [
    'ខូចពេលដឹកជញ្ជូន',
    'សើម / រហែកប្រអប់',
    'បាត់គ្រឿងបន្លាស់',
    'ផ្សេងៗ',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Theme(
      data: AppTheme.warehouseBlue(),
      child: Container(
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
                  Icons.report_outlined,
                  color: AppColors.statusUnpaid,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'សម្គាល់ទំនិញខូចខាត (${widget.orderCode})',
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'អាវយឺតកមូល (SK-TS01) • ចំនួន: 2',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 14),
            Text('មូលហេតុខូចខាត', style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _reasons.map((r) {
                return ChoiceChip(
                  label: Text(r),
                  selected: _reason == r,
                  onSelected: (_) => setState(() => _reason = r),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            AppCard(
              onTap: () {},
              backgroundColor: AppColors.lightSurfaceVariant,
              child: Column(
                children: [
                  const Icon(
                    Icons.photo_camera_outlined,
                    size: 32,
                    color: AppColors.warehouseBlue,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'ថតរូបភស្តុតាងទំនិញខូច (សម្រាប់ម្ចាស់ហាង)',
                    style: theme.textTheme.labelMedium,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            AppButton(
              label: 'បញ្ជាក់ថាខូចខាត',
              variant: AppButtonVariant.danger,
              onPressed: () {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('បានសម្គាល់ទំនិញខូចខាត')),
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
      ),
    );
  }
}
