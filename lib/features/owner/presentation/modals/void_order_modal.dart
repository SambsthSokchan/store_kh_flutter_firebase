import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/widgets.dart';

Future<void> showVoidOrderModal(
  BuildContext context, {
  String orderCode = '#INV-2602',
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _VoidOrderModalBody(orderCode: orderCode),
  );
}

class _VoidOrderModalBody extends StatefulWidget {
  const _VoidOrderModalBody({required this.orderCode});

  final String orderCode;

  @override
  State<_VoidOrderModalBody> createState() => _VoidOrderModalBodyState();
}

class _VoidOrderModalBodyState extends State<_VoidOrderModalBody> {
  String _reason = 'អតិថិជនបោះបង់';
  bool _autoRestock = true;
  final _noteController = TextEditingController();

  static const _reasons = [
    'អតិថិជនបោះបង់',
    'បញ្ចូលខុស',
    'អស់ស្តុក',
    'ដឹកជញ្ជូនបរាជ័យ',
  ];

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottomInset),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  color: AppColors.statusUnpaid,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'បោះបង់ការបញ្ជាទិញ ${widget.orderCode}',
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
            Text('មូលហេតុបោះបង់', style: theme.textTheme.labelLarge),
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
            AppInputField(
              label: 'កំណត់ចំណាំបន្ថែម',
              hintText: 'បញ្ជាក់មូលហេតុ...',
              controller: _noteController,
              maxLines: 2,
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('ដាក់ទំនិញចូលស្តុកវិញដោយស្វ័យប្រវត្តិ'),
              subtitle: const Text('Auto-restock items: +2 units'),
              value: _autoRestock,
              onChanged: (v) => setState(() => _autoRestock = v),
            ),
            const SizedBox(height: 14),
            AppButton(
              label: 'បញ្ជាក់ការបោះបង់',
              variant: AppButtonVariant.danger,
              onPressed: () {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('បានបោះបង់ ${widget.orderCode}')),
                );
              },
            ),
            const SizedBox(height: 8),
            AppButton(
              label: 'ត្រឡប់ក្រោយ',
              variant: AppButtonVariant.outline,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}
