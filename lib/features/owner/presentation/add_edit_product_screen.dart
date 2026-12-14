import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';

class AddEditProductScreen extends StatefulWidget {
  const AddEditProductScreen({super.key});

  @override
  State<AddEditProductScreen> createState() => _AddEditProductScreenState();
}

class _AddEditProductScreenState extends State<AddEditProductScreen> {
  final _nameController = TextEditingController();
  final _skuController = TextEditingController(text: 'SK-NEW01');
  final _sellPriceController = TextEditingController();
  final _costPriceController = TextEditingController();
  final _stockController = TextEditingController(text: '10');
  final _lowAlertController = TextEditingController(text: '5');
  String _category = 'សម្លៀកបំពាក់ និងម៉ូត';

  static const _categories = [
    'សម្លៀកបំពាក់ និងម៉ូត',
    'គ្រឿងឧបភោគបរិភោគ',
    'ភេសជ្ជៈ និងកាហ្វេ',
    'គ្រឿងសម្អាង',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _skuController.dispose();
    _sellPriceController.dispose();
    _costPriceController.dispose();
    _stockController.dispose();
    _lowAlertController.dispose();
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
        title: const Text('បន្ថែមទំនិញថ្មី'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard(
            onTap: () {},
            backgroundColor: AppColors.lightSurfaceVariant,
            child: Column(
              children: [
                const Icon(
                  Icons.photo_camera_outlined,
                  size: 36,
                  color: AppColors.brandEmeraldDark,
                ),
                const SizedBox(height: 8),
                Text('បញ្ចូលរូបភាពទំនិញ', style: theme.textTheme.labelLarge),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppInputField(
            label: 'ឈ្មោះទំនិញ',
            hintText: 'ឧ. អាវយឺត Stock Kh',
            controller: _nameController,
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: AppInputField(
                  label: 'លេខកូដ SKU',
                  controller: _skuController,
                ),
              ),
              const SizedBox(width: 10),
              AppButton(
                label: 'បង្កើតស្វ័យប្រវត្តិ',
                variant: AppButtonVariant.secondary,
                isFullWidth: false,
                onPressed: () {
                  setState(() {
                    _skuController.text = 'SK-${DateTime.now().millisecond}';
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text('ប្រភេទទំនិញ', style: theme.textTheme.labelLarge),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _categories.map((c) {
              return ChoiceChip(
                label: Text(c),
                selected: _category == c,
                onSelected: (_) => setState(() => _category = c),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: AppInputField(
                  label: 'តម្លៃលក់ (\$)',
                  hintText: '12.00',
                  controller: _sellPriceController,
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppInputField(
                  label: 'តម្លៃដើម (\$)',
                  hintText: '6.50',
                  helperText: 'សម្រាប់តែម្ចាស់ហាង',
                  controller: _costPriceController,
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: AppInputField(
                  label: 'ចំនួនស្តុកដំបូង',
                  controller: _stockController,
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppInputField(
                  label: 'កម្រិតជូនដំណឹងស្តុកទាប',
                  controller: _lowAlertController,
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          AppButton(
            label: 'រក្សាទុកទំនិញ',
            icon: Icons.save_outlined,
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('បានរក្សាទុកទំនិញដោយជោគជ័យ')),
              );
              context.pop();
            },
          ),
        ],
      ),
    );
  }
}
