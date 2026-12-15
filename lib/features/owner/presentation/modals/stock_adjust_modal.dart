import 'package:material_ui/material_ui.dart';

import '../../../../core/services/firebase/firestore_models.dart';
import '../../../../core/services/firebase/firestore_repositories.dart';
import '../../../../core/services/firebase/session_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/widgets.dart';

Future<void> showStockAdjustModal(
  BuildContext context, {
  String? initialProduct,
  String? productId,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _StockAdjustModalBody(
      initialProduct: initialProduct,
      productId: productId,
    ),
  );
}

class _StockAdjustModalBody extends StatefulWidget {
  const _StockAdjustModalBody({this.initialProduct, this.productId});

  final String? initialProduct;
  final String? productId;

  @override
  State<_StockAdjustModalBody> createState() => _StockAdjustModalBodyState();
}

class _StockAdjustModalBodyState extends State<_StockAdjustModalBody> {
  final _session = SessionService();
  final _productRepo = ProductRepository();
  final _productController = TextEditingController();
  final _qtyController = TextEditingController(text: '10');
  final _noteController = TextEditingController();

  String? _storeId;
  String? _selectedProductId;
  String _movementType = 'in'; // 'in', 'adjust', 'damaged'
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _selectedProductId = widget.productId;
    if (widget.initialProduct != null) {
      _productController.text = widget.initialProduct!;
    }
    _loadStore();
  }

  Future<void> _loadStore() async {
    final id = await _session.getStoreId();
    if (mounted) setState(() => _storeId = id);
  }

  @override
  void dispose() {
    _productController.dispose();
    _qtyController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _save(List<ProductModel> products) async {
    final text = _productController.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('សូមបញ្ចូល ឬជ្រើសរើសឈ្មោះទំនិញ')),
      );
      return;
    }

    final qty = int.tryParse(_qtyController.text) ?? 0;
    final delta = _movementType == 'damaged' ? -qty.abs() : qty;

    if (_storeId != null && _session.isFirebaseReady) {
      setState(() => _isSaving = true);
      try {
        final profile = await _session.getCurrentProfile();
        final matched = products.where(
          (p) =>
              p.id == _selectedProductId ||
              p.name.toLowerCase() == text.toLowerCase() ||
              p.sku.toLowerCase() == text.toLowerCase(),
        );

        if (matched.isNotEmpty) {
          await _productRepo.adjustStock(
            storeId: _storeId!,
            productId: matched.first.id,
            deltaQty: delta,
            movementType: _movementType,
            actorRole: profile?.role.value ?? 'owner',
            note: _noteController.text.trim(),
          );
        } else {
          final newId = 'SK-${DateTime.now().millisecondsSinceEpoch % 100000}';
          await _productRepo.upsertProduct(
            _storeId!,
            ProductModel(
              id: newId,
              name: text,
              sku: newId,
              category: 'ទូទៅ',
              sellPriceUsd: 0,
              costPriceUsd: 0,
              stockQty: delta < 0 ? 0 : delta,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('បរាជ័យ: $e')),
          );
          setState(() => _isSaving = false);
        }
        return;
      }
      if (mounted) setState(() => _isSaving = false);
    }

    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('បានរក្សាទុកចលនាស្តុកដោយជោគជ័យ')),
    );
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
      child: _storeId == null || !_session.isFirebaseReady
          ? _buildForm(context, const [])
          : StreamBuilder<List<ProductModel>>(
              stream: _productRepo.watchProducts(_storeId!),
              builder: (context, snapshot) {
                final products = snapshot.data ?? const <ProductModel>[];
                return _buildForm(context, products);
              },
            ),
    );
  }

  Widget _buildForm(BuildContext context, List<ProductModel> products) {
    final theme = Theme.of(context);
    final query = _productController.text.trim().toLowerCase();
    final suggestions = query.isEmpty
        ? products.take(4).toList()
        : products
            .where(
              (p) =>
                  p.name.toLowerCase().contains(query) ||
                  p.sku.toLowerCase().contains(query),
            )
            .take(4)
            .toList();

    return SingleChildScrollView(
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
              Text('បញ្ចូល / កែសម្រួលស្តុក', style: theme.textTheme.titleLarge),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AppInputField(
            label: 'ឈ្មោះទំនិញ ឬលេខកូដ SKU',
            hintText: 'វាយឈ្មោះទំនិញ ឬ SKU...',
            controller: _productController,
            prefixIcon: const Icon(Icons.inventory_2_outlined),
            onChanged: (_) => setState(() => _selectedProductId = null),
          ),
          if (suggestions.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: suggestions.map((p) {
                final selected = _selectedProductId == p.id;
                return ChoiceChip(
                  label: Text('${p.name} (${p.stockQty})'),
                  selected: selected,
                  onSelected: (_) => setState(() {
                    _selectedProductId = p.id;
                    _productController.text = p.name;
                  }),
                );
              }).toList(),
            ),
          ],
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
            isLoading: _isSaving,
            onPressed: () => _save(products),
          ),
        ],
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
            color: selected ? color.withValues(alpha: 0.12) : Colors.transparent,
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
