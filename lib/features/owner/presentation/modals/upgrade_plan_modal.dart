import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/widgets.dart';

Future<void> showUpgradePlanModal(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _UpgradePlanModalBody(),
  );
}

class _UpgradePlanModalBody extends StatefulWidget {
  const _UpgradePlanModalBody();

  @override
  State<_UpgradePlanModalBody> createState() => _UpgradePlanModalBodyState();
}

class _UpgradePlanModalBodyState extends State<_UpgradePlanModalBody> {
  String _selectedPlan = 'pro';
  final _promoController = TextEditingController();

  @override
  void dispose() {
    _promoController.dispose();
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
                Text('ដំឡើងគម្រោងហាង', style: theme.textTheme.titleLarge),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 10),
            AppCard(
              onTap: () => setState(() => _selectedPlan = 'starter'),
              borderColor: _selectedPlan == 'starter'
                  ? AppColors.brandEmerald
                  : theme.colorScheme.outline,
              backgroundColor: _selectedPlan == 'starter'
                  ? AppColors.brandEmeraldTint.withValues(alpha: 0.4)
                  : null,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Starter · \$6/ខែ ឬ \$60/ឆ្នាំ (24,600 ៛/ខែ)',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '300 ទំនិញ · បុគ្គលិក 3 · ការបញ្ជាទិញគ្មានកំណត់',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            AppCard(
              onTap: () => setState(() => _selectedPlan = 'pro'),
              borderColor: _selectedPlan == 'pro'
                  ? AppColors.brandEmerald
                  : theme.colorScheme.outline,
              backgroundColor: _selectedPlan == 'pro'
                  ? AppColors.brandEmeraldTint.withValues(alpha: 0.5)
                  : null,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Pro · \$18/ខែ ឬ \$180/ឆ្នាំ (73,800 ៛/ខែ)',
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      const AppBadge(
                        label: 'ពេញនិយម',
                        variant: AppBadgeVariant.success,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'ទំនិញគ្មានកំណត់ · បុគ្គលិក 15 · Telegram Bot Alerts',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: AppInputField(
                    label: 'លេខកូដបញ្ចុះតម្លៃ',
                    hintText: 'STOCKKH50',
                    controller: _promoController,
                  ),
                ),
                const SizedBox(width: 8),
                AppButton(
                  label: 'ប្រើប្រាស់',
                  variant: AppButtonVariant.secondary,
                  isFullWidth: false,
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('បានប្រើលេខកូដបញ្ចុះតម្លៃ')),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 14),
            AppCard(
              backgroundColor: AppColors.lightSurfaceVariant,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ទូទាត់តាម KHQR (ABA / Wing)',
                    style: theme.textTheme.labelLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'ស្កេនបង់ \$18.00 (73,800 ៛) រួចផ្ទុកបង្កាន់ដៃ។',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(
                        Icons.qr_code_2,
                        size: 42,
                        color: AppColors.warehouseBlue,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'ABA_Pro_Slip.jpg',
                              style: theme.textTheme.labelLarge,
                            ),
                            Text(
                              'បញ្ចូលបង្កាន់ដៃផ្ទេរប្រាក់ KHQR',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.check_circle,
                        color: AppColors.brandEmerald,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            AppButton(
              label: 'ផ្ញើសំណើដំឡើងគម្រោង',
              onPressed: () {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('បានផ្ញើសំណើដំឡើងគម្រោងទៅ Admin'),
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
