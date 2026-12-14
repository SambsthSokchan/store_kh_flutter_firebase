import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _allRead = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('ការជូនដំណឹង'),
        actions: [
          TextButton(
            onPressed: () => setState(() => _allRead = true),
            child: const Text('កត់ត្រាថាបានអានទាំងអស់'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('ថ្ងៃនេះ', style: theme.textTheme.labelLarge),
          const SizedBox(height: 10),
          _NotificationCard(
            icon: Icons.workspace_premium_outlined,
            iconColor: AppColors.statusPending,
            title: 'សាកល្បង Pro នៅសល់ ៣ ថ្ងៃ',
            badge: const AppBadge(
              label: 'ម្ចាស់ហាង',
              variant: AppBadgeVariant.warning,
            ),
            body: 'ដំឡើងគម្រោងដើម្បីបន្តប្រើប្រាស់ Telegram Bot Alerts។',
            time: '១៥ នាទីមុន',
            unread: !_allRead,
          ),
          const SizedBox(height: 10),
          _NotificationCard(
            icon: Icons.warning_amber_rounded,
            iconColor: AppColors.statusUnpaid,
            title: 'ស្តុកតិច: អង្ករផ្កាម្លិះ ៥គក',
            body: 'នៅសល់ត្រឹមតែ ២ ថង់ប៉ុណ្ណោះក្នុងឃ្លាំង។',
            time: '១ ម៉ោងមុន',
            unread: !_allRead,
          ),
          const SizedBox(height: 10),
          _NotificationCard(
            icon: Icons.inventory_2_outlined,
            iconColor: AppColors.warehouseBlue,
            title: 'ការបញ្ជាទិញ #INV-2603 រង់ចាំខ្ចប់',
            body: 'បង្កើតដោយបុគ្គលិកលក់ · សម្រាប់អ្នកគ្រប់គ្រងស្តុក។',
            time: '២ ម៉ោងមុន',
            unread: false,
          ),
          const SizedBox(height: 20),
          Text('ម្សិលមិញ', style: theme.textTheme.labelLarge),
          const SizedBox(height: 10),
          const _NotificationCard(
            icon: Icons.verified_outlined,
            iconColor: AppColors.brandEmeraldDark,
            title: 'បានផ្ទៀងផ្ទាត់ COD #INV-2599',
            body: 'ទទួលបាន \$24.00 (98,400 ៛) ពីអតិថិជន។',
            time: 'ម្សិលមិញ ១៧:៤០',
            unread: false,
          ),
        ],
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.body,
    required this.time,
    required this.unread,
    this.badge,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String body;
  final String time;
  final bool unread;
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      backgroundColor: unread
          ? AppColors.brandEmeraldTint.withValues(alpha: 0.4)
          : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(title, style: theme.textTheme.titleMedium),
                    ),
                    ?badge,
                  ],
                ),
                const SizedBox(height: 4),
                Text(body, style: theme.textTheme.bodyMedium),
                const SizedBox(height: 6),
                Text(time, style: theme.textTheme.labelSmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
