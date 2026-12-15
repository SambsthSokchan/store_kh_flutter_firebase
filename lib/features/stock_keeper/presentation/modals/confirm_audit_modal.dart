import 'package:material_ui/material_ui.dart';

import '../../../../core/services/firebase/firestore_repositories.dart';
import '../../../../core/services/firebase/session_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/widgets.dart';

Future<void> showConfirmAuditModal(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _ConfirmAuditModalBody(),
  );
}

class _ConfirmAuditModalBody extends StatefulWidget {
  const _ConfirmAuditModalBody();

  @override
  State<_ConfirmAuditModalBody> createState() => _ConfirmAuditModalBodyState();
}

class _ConfirmAuditModalBodyState extends State<_ConfirmAuditModalBody> {
  final _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Theme(
      data: AppTheme.warehouseBlue(),
      child: Container(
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
                  const Icon(Icons.fact_check, color: AppColors.warehouseBlue),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'បញ្ជាក់លទ្ធផលរាប់ស្តុក',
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
              AppCard(
                child: Column(
                  children: [
                    _AuditRow(label: 'ទំនិញបានរាប់សរុប', value: '42 / 42 SKUs'),
                    const Divider(height: 16),
                    _AuditRow(
                      label: 'ត្រឹមត្រូវតាមប្រព័ន្ធ',
                      value: '39 SKUs',
                      valueColor: AppColors.brandEmeraldDark,
                    ),
                    const Divider(height: 16),
                    _AuditRow(
                      label: 'ខុសគ្នា / បាត់បង់',
                      value: '3 SKUs (-5 ឯកតា)',
                      valueColor: AppColors.statusUnpaid,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              AppInputField(
                label: 'កំណត់ចំណាំជូនម្ចាស់ហាង',
                hintText: 'បញ្ជាក់មូលហេតុខុសគ្នា...',
                controller: _noteController,
                maxLines: 2,
              ),
              const SizedBox(height: 8),
              Text(
                'ស្តុកក្នុងប្រព័ន្ធនឹងត្រូវធ្វើបច្ចុប្បន្នភាព ហើយផ្ញើដំណឹងទៅម្ចាស់ហាង',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              AppButton(
                label: 'បញ្ជាក់ និងកែតម្រូវស្តុក',
                onPressed: () async {
                  final session = SessionService();
                  final storeId = await session.getStoreId();
                  if (storeId != null && session.isFirebaseReady) {
                    await OperationsRepository().submitStockAudit(
                      storeId: storeId,
                      totalSkus: 42,
                      matchedSkus: 39,
                      discrepantSkus: 3,
                      note: _noteController.text.trim(),
                    );
                  }
                  if (!context.mounted) return;
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('បានកែតម្រូវស្តុក និងផ្ញើដំណឹងទៅម្ចាស់ហាង'),
                    ),
                  );
                },
              ),
              const SizedBox(height: 8),
              AppButton(
                label: 'ពិនិត្យម្តងទៀត',
                variant: AppButtonVariant.outline,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AuditRow extends StatelessWidget {
  const _AuditRow({required this.label, required this.value, this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: theme.textTheme.bodyMedium),
        Text(
          value,
          style: AppTheme.tabular(
            theme.textTheme.labelLarge,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
