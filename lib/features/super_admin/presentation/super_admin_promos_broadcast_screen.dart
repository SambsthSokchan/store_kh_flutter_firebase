import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';
import 'modals/create_promo_code_modal.dart';

class SuperAdminPromosBroadcastScreen extends StatefulWidget {
  const SuperAdminPromosBroadcastScreen({super.key});

  @override
  State<SuperAdminPromosBroadcastScreen> createState() =>
      _SuperAdminPromosBroadcastScreenState();
}

class _SuperAdminPromosBroadcastScreenState
    extends State<SuperAdminPromosBroadcastScreen> {
  final _messageController = TextEditingController(
    text: 'ប្រព័ន្ធនឹងធ្វើបច្ចុប្បន្នភាពមុខងារ KHQR ថ្មីនៅម៉ោង ១១:០០ យប់នេះ។ សូមអរគុណ!',
  );

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('ប្រូម៉ូសិន និងសេចក្តីជូនដំណឹង')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('លេខកូដបញ្ចុះតម្លៃ', style: theme.textTheme.titleMedium),
              AppButton(
                label: '+ បង្កើតកូដថ្មី',
                isFullWidth: false,
                height: 38,
                onPressed: () => showCreatePromoCodeModal(context),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...[
            ('STARTUP2026', '48/100', 'ឥតគិតថ្លៃ Pro 3 ខែ'),
            ('KHMERNEWYEAR', '15/50', 'បញ្ចុះ 50% Starter'),
          ].map(
            (p) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(p.$1, style: theme.textTheme.titleMedium),
                            const SizedBox(width: 8),
                            const AppBadge(
                              label: 'សកម្ម',
                              variant: AppBadgeVariant.success,
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(p.$3, style: theme.textTheme.bodySmall),
                      ],
                    ),
                    Text(p.$2, style: theme.textTheme.labelLarge),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text('ផ្ទាំងជូនដំណឹងប្រព័ន្ធ', style: theme.textTheme.titleMedium),
          const SizedBox(height: 10),
          AppInputField(
            label: 'សារជូនដំណឹងសម្រាប់ម្ចាស់ហាងទាំងអស់',
            controller: _messageController,
            maxLines: 3,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          AppCard(
            backgroundColor: AppColors.darkBackground,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.campaign, color: AppColors.darkWarning),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'មើលជាមុន (Live Preview)',
                        style: theme.textTheme.labelMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _messageController.text,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppButton(
            label: 'ផ្សាយសេចក្តីជូនដំណឹង',
            icon: Icons.send,
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('បានផ្សាយសេចក្តីជូនដំណឹងទៅគ្រប់ហាងទាំងអស់'),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
