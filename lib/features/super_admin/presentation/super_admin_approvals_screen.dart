import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';

class SuperAdminApprovalsScreen extends StatefulWidget {
  const SuperAdminApprovalsScreen({super.key});

  @override
  State<SuperAdminApprovalsScreen> createState() =>
      _SuperAdminApprovalsScreenState();
}

class _SuperAdminApprovalsScreenState extends State<SuperAdminApprovalsScreen> {
  String _tab = 'pending';
  int _durationDays = 30;
  String? _rejectReason;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('អនុម័តបង្កាន់ដៃ')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('រង់ចាំ (5)'),
                  selected: _tab == 'pending',
                  onSelected: (_) => setState(() => _tab = 'pending'),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('បានអនុម័ត (42)'),
                  selected: _tab == 'approved',
                  onSelected: (_) => setState(() => _tab = 'approved'),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('បានបដិសេធ (3)'),
                  selected: _tab == 'rejected',
                  onSelected: (_) => setState(() => _tab = 'rejected'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ហាងសុខា មីនីម៉ាត',
                          style: theme.textTheme.titleMedium,
                        ),
                        Text(
                          '#ST-104 · +855 12 345 678',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                    const AppBadge(
                      label: 'រង់ចាំ',
                      variant: AppBadgeVariant.warning,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'Pro — \$18.00 / 73,800 ៛',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: AppColors.darkPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.darkBackground,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.darkOutline),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.receipt,
                        size: 34,
                        color: AppColors.darkSecondary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'ABA_KHQR_Transfer_Slip.jpg',
                              style: theme.textTheme.labelLarge,
                            ),
                            Text(
                              'Ref #9928371 · #ST-104',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.zoom_in, color: AppColors.darkSecondary),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Text('រយៈពេលគម្រោង', style: theme.textTheme.labelLarge),
                const SizedBox(height: 8),
                Row(
                  children: [30, 365].map((d) {
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Center(child: Text('$d ថ្ងៃ')),
                          selected: _durationDays == d,
                          onSelected: (_) => setState(() => _durationDays = d),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                AppButton(
                  label: 'អនុម័ត និងដំណើរការ',
                  icon: Icons.verified_outlined,
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('បានអនុម័តគម្រោង Pro រួចរាល់'),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                Text('មូលហេតុបដិសេធរហ័ស', style: theme.textTheme.labelMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children:
                      [
                        'ទឹកប្រាក់មិនត្រឹមត្រូវ',
                        'រូបភាពមិនច្បាស់',
                        'លេខយោងស្ទួន',
                      ].map((r) {
                        return ChoiceChip(
                          label: Text(r),
                          selected: _rejectReason == r,
                          onSelected: (_) => setState(() => _rejectReason = r),
                        );
                      }).toList(),
                ),
                const SizedBox(height: 10),
                AppButton(
                  label: 'បដិសេធ',
                  variant: AppButtonVariant.danger,
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('បានបដិសេធបង្កាន់ដៃ')),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
