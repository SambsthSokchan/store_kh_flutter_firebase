import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/widgets.dart';

Future<void> showAddStaffModal(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _AddStaffModalBody(),
  );
}

class _AddStaffModalBody extends StatefulWidget {
  const _AddStaffModalBody();

  @override
  State<_AddStaffModalBody> createState() => _AddStaffModalBodyState();
}

class _AddStaffModalBodyState extends State<_AddStaffModalBody> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  String _role = 'sales'; // 'sales' or 'stock'

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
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
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('បន្ថែមបុគ្គលិកថ្មី', style: theme.textTheme.titleLarge),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 12),
            AppInputField(
              label: 'ឈ្មោះបុគ្គលិក',
              hintText: 'ឧ. សុភា លី',
              controller: _nameController,
            ),
            const SizedBox(height: 14),
            AppInputField(
              label: 'លេខទូរស័ព្ទ',
              hintText: '+855 12 888 303',
              controller: _phoneController,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 16),
            Text('ជ្រើសរើសតួនាទី', style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: const Center(child: Text('បុគ្គលិកលក់')),
                    selected: _role == 'sales',
                    onSelected: (_) => setState(() => _role = 'sales'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ChoiceChip(
                    label: const Center(child: Text('អ្នកគ្រប់គ្រងស្តុក')),
                    selected: _role == 'stock',
                    onSelected: (_) => setState(() => _role = 'stock'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            AppCard(
              backgroundColor: _role == 'sales'
                  ? AppColors.brandEmeraldTint
                  : AppColors.warehouseBlueTint,
              borderColor: Colors.transparent,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _role == 'sales'
                        ? 'សិទ្ធិប្រើប្រាស់ (បុគ្គលិកលក់)'
                        : 'សិទ្ធិប្រើប្រាស់ (អ្នកគ្រប់គ្រងស្តុក)',
                    style: theme.textTheme.labelLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _role == 'sales'
                        ? 'អាចបង្កើតការបញ្ជាទិញលក់ និងពិនិត្យស្តុក។ មិនអាចមើលថ្លៃដើម ឬរបាយការណ៍ប្រាក់ចំណេញទេ។'
                        : 'អាចរាប់ស្តុក បញ្ចូលស្តុក និងខ្ចប់ទំនិញ។ មិនអាចមើលតម្លៃលក់ ថ្លៃដើម ឬរបាយការណ៍ប្រាក់ចំណេញទេ។',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            AppButton(
              label: 'អញ្ជើញបុគ្គលិក',
              icon: Icons.person_add_outlined,
              onPressed: () {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('បានផ្ញើការអញ្ជើញទៅបុគ្គលិកថ្មី'),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
