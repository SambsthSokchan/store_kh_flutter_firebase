import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';
import 'modals/add_staff_modal.dart';
import 'modals/upgrade_plan_modal.dart';

class StaffManagementScreen extends StatelessWidget {
  const StaffManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('គ្រប់គ្រងបុគ្គលិក'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showAddStaffModal(context),
        backgroundColor: AppColors.brandEmerald,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add_outlined),
        label: const Text('+ បន្ថែមបុគ្គលិកថ្មី'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
        children: [
          AppCard(
            backgroundColor: AppColors.brandEmeraldTint,
            borderColor: AppColors.brandEmerald.withValues(alpha: 0.3),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'បុគ្គលិកបច្ចុប្បន្ន: 2 / 3 នាក់ (គម្រោង Starter)',
                    style: theme.textTheme.labelLarge,
                  ),
                ),
                TextButton(
                  onPressed: () => showUpgradePlanModal(context),
                  child: const Text('ដំឡើងគម្រោង'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          ...[
            (
              'ចត',
              'ចាន់ តារា',
              '+855 12 888 101',
              'ម្ចាស់ហាង',
              AppBadgeVariant.success,
            ),
            (
              'វស',
              'វណ្ណា សុខ',
              '+855 12 888 202',
              'អ្នកគ្រប់គ្រងស្តុក',
              AppBadgeVariant.info,
            ),
            (
              'សភ',
              'សុភា លី',
              '+855 12 888 303',
              'បុគ្គលិកលក់',
              AppBadgeVariant.neutral,
            ),
          ].map(
            (s) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: AppColors.lightSurfaceVariant,
                      child: Text(
                        s.$1,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s.$2, style: theme.textTheme.titleMedium),
                          Text(s.$3, style: theme.textTheme.bodySmall),
                          const SizedBox(height: 6),
                          AppBadge(label: s.$4, variant: s.$5),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () => showAddStaffModal(context),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
