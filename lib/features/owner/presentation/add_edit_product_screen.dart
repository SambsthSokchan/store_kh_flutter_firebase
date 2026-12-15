import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/services/firebase/firestore_models.dart';
import '../../../core/services/firebase/firestore_repositories.dart';
import '../../../core/services/firebase/session_service.dart';
import '../../../core/services/firebase/storage_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';

class AddEditProductScreen extends StatefulWidget {
  const AddEditProductScreen({super.key});

  @override
  State<AddEditProductScreen> createState() => _AddEditProductScreenState();
}

class _AddEditProductScreenState extends State<AddEditProductScreen> {
  final _session = SessionService();
  final _productRepo = ProductRepository();
  final _storage = StorageService();
  final _picker = ImagePicker();

  final _nameController = TextEditingController();
  final _skuController = TextEditingController(text: 'SK-NEW01');
  final _sellPriceController = TextEditingController();
  final _costPriceController = TextEditingController();
  final _stockController = TextEditingController(text: '10');
  final _lowAlertController = TextEditingController(text: '5');

  String _category = 'សម្លៀកបំពាក់ និងម៉ូត';
  Uint8List? _imageBytes;
  bool _isSaving = false;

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

  Future<void> _pickImage(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        imageQuality: 80,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (mounted) setState(() => _imageBytes = bytes);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('មិនអាចជ្រើសរើសរូបភាព: $e')),
        );
      }
    }
  }

  void _showImageSourcePicker() {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('ជ្រើសរើសពីវិចិត្រសាល (Gallery)'),
              onTap: () {
                Navigator.of(ctx).pop();
                _pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('ថតរូបថ្មី (Camera)'),
              onTap: () {
                Navigator.of(ctx).pop();
                _pickImage(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveProduct() async {
    final storeId = await _session.getStoreId();
    if (storeId != null && _session.isFirebaseReady) {
      setState(() => _isSaving = true);
      try {
        final sku = _skuController.text.trim();
        final productId =
            sku.isEmpty ? 'P-${DateTime.now().millisecondsSinceEpoch}' : sku;

        String? imageUrl;
        if (_imageBytes != null) {
          try {
            imageUrl = await _storage.uploadProductPhoto(
              storeId: storeId,
              productId: productId,
              bytes: _imageBytes!,
            );
          } catch (_) {
            // Save product even if Storage bucket isn't configured yet
          }
        }

        final product = ProductModel(
          id: productId,
          name: _nameController.text.trim().isEmpty
              ? 'ទំនិញថ្មី'
              : _nameController.text.trim(),
          sku: sku,
          category: _category,
          sellPriceUsd: double.tryParse(_sellPriceController.text) ?? 0,
          costPriceUsd: double.tryParse(_costPriceController.text) ?? 0,
          stockQty: int.tryParse(_stockController.text) ?? 0,
          lowStockThreshold: int.tryParse(_lowAlertController.text) ?? 5,
          imageUrl: imageUrl,
        );
        await _productRepo.upsertProduct(storeId, product);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('មិនអាចរក្សាទុកទំនិញ: $e')),
          );
          setState(() => _isSaving = false);
        }
        return;
      }
      if (mounted) setState(() => _isSaving = false);
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('បានរក្សាទុកទំនិញដោយជោគជ័យ')),
    );
    context.pop();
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
            onTap: _showImageSourcePicker,
            padding: _imageBytes != null ? EdgeInsets.zero : const EdgeInsets.all(16),
            backgroundColor: AppColors.lightSurfaceVariant,
            child: _imageBytes != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        Image.memory(
                          _imageBytes!,
                          height: 160,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(9999),
                            ),
                            child: const Text(
                              'ផ្លាស់ប្តូររូបភាព',
                              style: TextStyle(color: Colors.white, fontSize: 12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                : Column(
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
            isLoading: _isSaving,
            onPressed: _saveProduct,
          ),
        ],
      ),
    );
  }
}
