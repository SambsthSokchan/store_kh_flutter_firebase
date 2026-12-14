import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/widgets.dart';

Future<void> showStockAdjustModal(
  BuildContext context, {
  String? initialProduct,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _StockAdjustModalBody(initialProduct: initialProduct),
  );
}

class _StockAdjustModalBody extends StatefulWidget {
  const _StockAdjustModalBody({this.initialProduct});

  final String? initialProduct;

  @override
  State<_StockAdjustModalBody> createState() => _StockAdjustModalBodyState();
}

class _StockAdjustModalBodyState extends State<_StockAdjustModalBody> {
  late String _selectedProduct;
  String _movementType = 'in'; // 'in', 'adjust', 'damaged'
  final _qtyController = TextEditingController(text: '10');
  final _noteController = TextEditingController();

  static const _products = [
    'អាវយឺត Stock Kh (SK-TS01) · ស្តុក: 24',
    'អង្ករផ្កាម្លិះ ៥គក (SKU-004) · ស្តុក: 2',
    'កាហ្វេឡាតេទឹកកក (SKU-027) · ស្តុក: 3',
    'ទឹកដោះគោខាប់ ៣៨០ក្រ (SKU-019) · ស្តុក: 0',
  ];

  @override
  void initState() {
    super.initState();
    _selectedProduct = widget.initialProduct ?? _products.first;
  }

  @override
  void dispose() {
    _qtyController.dispose();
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
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.outline,
                  borderRadius: BorderRadius.circular(9999),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'បញ្ចូល / កែសម្រួលស្តុក',
                  style: theme.textTheme.titleLarge,
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text('ជ្រើសរើសទំនិញ', style: theme.textTheme.labelLarge),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              initialValue: _products.contains(_selectedProduct)
                  ? _selectedProduct
                  : _products.first,
              isExpanded: true,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
              ),
              items: _products
                  .map(
                    (p) => DropdownMenuItem(
                      value: p,
                      child: Text(p, overflow: TextOverflow.ellipsis),
                    ),
                  )
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedProduct = val);
              },
            ),
            const SizedBox(height: 16),
            Text('ប្រភេទចលនាស្តុក', style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            Row(
              children: [
                _MovementChip(
                  label: 'ស្តុកចូល (+)',
                  selected: _movementType == 'in',
                  color: AppColors.brandEmeraldDark,
                  onTap: () => setState(() => _movementType = 'in'),
                ),
                const SizedBox(width: 8),
                _MovementChip(
                  label: 'កែសម្រួល',
                  selected: _movementType == 'adjust',
                  color: AppColors.warehouseBlue,
                  onTap: () => setState(() => _movementType = 'adjust'),
                ),
                const SizedBox(width: 8),
                _MovementChip(
                  label: 'ខូច (-)',
                  selected: _movementType == 'damaged',
                  color: AppColors.statusUnpaid,
                  onTap: () => setState(() => _movementType = 'damaged'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            AppInputField(
              label: 'បរិមាណ (ចំនួន)',
              hintText: '10',
              controller: _qtyController,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 14),
            AppInputField(
              label: 'កំណត់ចំណាំ (ស្រេចចិត្ត)',
              hintText: 'ឧ. ទំនិញមកដល់ថ្មីពីអ្នកផ្គត់ផ្គង់',
              controller: _noteController,
              maxLines: 2,
            ),
            const SizedBox(height: 20),
            AppButton(
              label: 'រក្សាទុកចលនាស្តុក',
              icon: Icons.check,
              onPressed: () {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('បានរក្សាទុកចលនាស្តុកដោយជោគជ័យ'),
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

class _MovementChip extends StatelessWidget {
  const _MovementChip({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected
                ? color.withValues(alpha: 0.12)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? color : Theme.of(context).colorScheme.outline,
              width: selected ? 1.5 : 1,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: selected
                  ? color
                  : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}
