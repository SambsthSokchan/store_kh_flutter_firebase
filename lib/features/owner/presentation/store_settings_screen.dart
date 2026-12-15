import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/services/firebase/firestore_models.dart';
import '../../../core/services/firebase/firestore_repositories.dart';
import '../../../core/services/firebase/session_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';

class StoreSettingsScreen extends StatefulWidget {
  const StoreSettingsScreen({super.key});

  @override
  State<StoreSettingsScreen> createState() => _StoreSettingsScreenState();
}

class _StoreSettingsScreenState extends State<StoreSettingsScreen> {
  final _storeNameController = TextEditingController(text: 'ហាងសុខា មីនីម៉ាត');
  final _phoneController = TextEditingController(text: '12 888 101');
  final _addressController = TextEditingController(
    text: 'ផ្ទះលេខ ៤៥ ផ្លូវ ២៧១ សង្កាត់ទឹកថ្លា ខណ្ឌសែនសុខ ភ្នំពេញ',
  );
  final _rateController = TextEditingController(text: '4100');
  String _selectedType = 'មីនីម៉ាត និងគ្រឿងទេស';
  bool _saved = false;

  static const _types = [
    'មីនីម៉ាត និងគ្រឿងទេស',
    'ហាងសម្លៀកបំពាក់ និងកាបូប',
    'ហាងគ្រឿងសម្អាង',
    'ភេសជ្ជៈ និងអាហារសម្រន់',
  ];

  @override
  void dispose() {
    _storeNameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _rateController.dispose();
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
        title: const Text('ការកំណត់ហាង'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.storefront_outlined,
                      color: AppColors.brandEmeraldDark,
                    ),
                    const SizedBox(width: 8),
                    Text('ព័ត៌មានហាង', style: theme.textTheme.titleMedium),
                  ],
                ),
                const SizedBox(height: 16),
                AppInputField(
                  label: 'ឈ្មោះហាង',
                  controller: _storeNameController,
                ),
                const SizedBox(height: 14),
                Text('ប្រភេទអាជីវកម្ម', style: theme.textTheme.labelLarge),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  initialValue: _selectedType,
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
                  items: _types
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _selectedType = v);
                  },
                ),
                const SizedBox(height: 14),
                AppInputField(
                  label: 'លេខទូរស័ព្ទហាង',
                  controller: _phoneController,
                  prefixIcon: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                    child: Text('+855', style: theme.textTheme.labelLarge),
                  ),
                ),
                const SizedBox(height: 14),
                AppInputField(
                  label: 'អាសយដ្ឋាន',
                  controller: _addressController,
                  maxLines: 2,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.currency_exchange,
                      color: AppColors.brandEmeraldDark,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'រូបិយប័ណ្ណ និងការទូទាត់',
                      style: theme.textTheme.titleMedium,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                AppInputField(
                  label: 'អត្រាប្តូរប្រាក់លំនាំដើម (\$1 = ៛)',
                  helperText: 'ប្រើសម្រាប់គណនាតម្លៃលើវិក្កយបត្រ និងរបាយការណ៍',
                  controller: _rateController,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                Text('រូបភាព KHQR របស់ហាង', style: theme.textTheme.labelLarge),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.lightSurfaceVariant,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: theme.colorScheme.outline),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.qr_code_2,
                          size: 40,
                          color: AppColors.warehouseBlue,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'ABA KHQR',
                              style: theme.textTheme.titleMedium,
                            ),
                            Text(
                              'SOKHA MINI MART',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      AppButton(
                        label: 'ផ្លាស់ប្តូររូបភាព',
                        variant: AppButtonVariant.outline,
                        isFullWidth: false,
                        height: 40,
                        icon: Icons.upload_outlined,
                        onPressed: () {},
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.send_outlined,
                      color: AppColors.warehouseBlue,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'ការភ្ជាប់ Telegram Bot',
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    const AppBadge(
                      label: 'Pro',
                      variant: AppBadgeVariant.warning,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'ផ្ញើរបាយការណ៍ប្រចាំថ្ងៃ និងដំណឹងស្តុកទាបទៅ Telegram',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                AppButton(
                  label: 'ភ្ជាប់ Telegram Chat ID',
                  variant: AppButtonVariant.secondary,
                  icon: Icons.link,
                  onPressed: () {},
                ),
              ],
            ),
          ),
          if (_saved) ...[
            const SizedBox(height: 12),
            const AppBadge(
              label: 'បានរក្សាទុកការកំណត់ហាងដោយជោគជ័យ',
              variant: AppBadgeVariant.success,
              icon: Icons.check_circle,
            ),
          ],
          const SizedBox(height: 16),
          AppButton(
            label: 'រក្សាទុកការកំណត់',
            icon: Icons.save_outlined,
            onPressed: () async {
              final session = SessionService();
              final storeId = await session.getStoreId();
              if (storeId != null && session.isFirebaseReady) {
                await StoreRepository().saveStoreSettings(
                  StoreSettings(
                    id: storeId,
                    name: _storeNameController.text.trim(),
                    phone: _phoneController.text.trim(),
                    address: _addressController.text.trim(),
                    businessType: _selectedType,
                    exchangeRate: double.tryParse(_rateController.text) ?? 4100,
                  ),
                );
              }
              if (mounted) setState(() => _saved = true);
            },
          ),
        ],
      ),
    );
  }
}
