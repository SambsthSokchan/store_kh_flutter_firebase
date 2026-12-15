import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/widgets.dart';

Future<void> showStoreActionModal(
  BuildContext context, {
  String storeName = 'ហាងសុខា មីនីម៉ាត • #ST-104',
  bool initialSuspend = false,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _StoreActionModalBody(
      storeName: storeName,
      initialSuspend: initialSuspend,
    ),
  );
}

class _StoreActionModalBody extends StatefulWidget {
  const _StoreActionModalBody({
    required this.storeName,
    required this.initialSuspend,
  });

  final String storeName;
  final bool initialSuspend;

  @override
  State<_StoreActionModalBody> createState() => _StoreActionModalBodyState();
}

class _StoreActionModalBodyState extends State<_StoreActionModalBody> {
  late bool _isSuspendTab;
  int _extendDays = 14;
  String _suspendReason = 'មិនទាន់បង់ប្រាក់';

  @override
  void initState() {
    super.initState();
    _isSuspendTab = widget.initialSuspend;
  }

  @override
  Widget build(BuildContext context) {
    final dark = AppTheme.emeraldLight();
    return Theme(
      data: dark,
      child: Builder(
        builder: (context) {
          final theme = Theme.of(context);
          return Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.storeName,
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          const AppBadge(
                            label: 'សាកល្បង — នៅសល់ 3 ថ្ងៃ',
                            variant: AppBadgeVariant.warning,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: ChoiceChip(
                        label: const Center(child: Text('ពន្យារសាកល្បង')),
                        selected: !_isSuspendTab,
                        onSelected: (_) =>
                            setState(() => _isSuspendTab = false),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ChoiceChip(
                        label: const Center(child: Text('ផ្អាកហាង')),
                        selected: _isSuspendTab,
                        onSelected: (_) => setState(() => _isSuspendTab = true),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (!_isSuspendTab) ...[
                  Text(
                    'ជ្រើសរើសរយៈពេលបន្ថែម',
                    style: theme.textTheme.labelLarge,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [7, 14, 30].map((d) {
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Center(child: Text('+$d ថ្ងៃ')),
                            selected: _extendDays == d,
                            onSelected: (_) => setState(() => _extendDays = d),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  AppCard(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'ថ្ងៃផុតកំណត់ថ្មី:',
                          style: theme.textTheme.bodyMedium,
                        ),
                        Text(
                          '22 ធ្នូ 2026',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: AppColors.brandEmeraldDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  AppButton(
                    label: 'បញ្ជាក់ការពន្យារពេល',
                    onPressed: () {
                      Navigator.of(context).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('បានពន្យារសាកល្បង +$_extendDays ថ្ងៃ'),
                        ),
                      );
                    },
                  ),
                ] else ...[
                  Row(
                    children: [
                      const Icon(
                        Icons.warning_amber_rounded,
                        color: AppColors.statusUnpaid,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'មូលហេតុផ្អាកហាង',
                        style: theme.textTheme.labelLarge,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children:
                        [
                          'បំពានគោលការណ៍',
                          'សំណើពីម្ចាស់ហាង',
                          'មិនទាន់បង់ប្រាក់',
                        ].map((r) {
                          return ChoiceChip(
                            label: Text(r),
                            selected: _suspendReason == r,
                            onSelected: (_) =>
                                setState(() => _suspendReason = r),
                          );
                        }).toList(),
                  ),
                  const SizedBox(height: 16),
                  AppButton(
                    label: 'បញ្ជាក់ការផ្អាកហាង',
                    variant: AppButtonVariant.danger,
                    onPressed: () {
                      Navigator.of(context).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('បានផ្អាកហាងដោយជោគជ័យ')),
                      );
                    },
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
