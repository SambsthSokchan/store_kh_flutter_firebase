import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/widgets.dart';

Future<void> showTelegramReportModal(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _TelegramReportModalBody(),
  );
}

class _TelegramReportModalBody extends StatefulWidget {
  const _TelegramReportModalBody();

  @override
  State<_TelegramReportModalBody> createState() =>
      _TelegramReportModalBodyState();
}

class _TelegramReportModalBodyState extends State<_TelegramReportModalBody> {
  String _period = 'month';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.send, color: AppColors.warehouseBlue),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'ផ្ញើរបាយការណ៍ទៅ Telegram',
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
          Text('រយៈពេលរបាយការណ៍', style: theme.textTheme.labelLarge),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: const Center(child: Text('ថ្ងៃនេះ')),
                  selected: _period == 'today',
                  onSelected: (_) => setState(() => _period = 'today'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ChoiceChip(
                  label: const Center(child: Text('សប្តាហ៍នេះ')),
                  selected: _period == 'week',
                  onSelected: (_) => setState(() => _period = 'week'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ChoiceChip(
                  label: const Center(child: Text('ខែនេះ')),
                  selected: _period == 'month',
                  onSelected: (_) => setState(() => _period = 'month'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'មើលសារជាមុន (Telegram Preview)',
            style: theme.textTheme.labelMedium,
          ),
          const SizedBox(height: 6),
          AppCard(
            backgroundColor: AppColors.lightSurfaceVariant,
            child: Text(
              '📊 របាយការណ៍ Stock Kh (ខែធ្នូ)\n'
              '💰 ចំណូលសរុប: \$4,820.00\n'
              '📈 ចំណេញសុទ្ធ: \$1,542.40 (32%)\n'
              '📦 ការបញ្ជាទិញ: 184 | COD ជំពាក់: \$85.00',
              style: theme.textTheme.bodyMedium,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.chat_bubble_outline,
                size: 16,
                color: AppColors.warehouseBlue,
              ),
              const SizedBox(width: 6),
              Text(
                'Telegram Chat: ហាងសុខា មីនីម៉ាត (Owner)',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 18),
          AppButton(
            label: 'ផ្ញើឥឡូវនេះ',
            icon: Icons.send,
            onPressed: () {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('បានផ្ញើរបាយការណ៍ទៅ Telegram ជោគជ័យ'),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
