import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/services/firebase/session_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _session = SessionService();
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
      body: !_session.isFirebaseReady
          ? ListView(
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
              ],
            )
          : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('announcements')
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                final docs = snapshot.data?.docs ?? const [];
                if (docs.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: AppCard(
                        child: Text(
                          'មិនទាន់មានការជូនដំណឹងថ្មីទេ។',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    ),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: docs.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final data = docs[index].data();
                    final message = (data['message'] as String?) ?? '';
                    final ts = (data['createdAt'] as Timestamp?)?.toDate();
                    final timeStr = ts != null
                        ? '${ts.hour.toString().padLeft(2, '0')}:${ts.minute.toString().padLeft(2, '0')}'
                        : 'ថ្មីៗនេះ';
                    return _NotificationCard(
                      icon: Icons.campaign_outlined,
                      iconColor: AppColors.brandEmeraldDark,
                      title: 'សេចក្តីជូនដំណឹងពីប្រព័ន្ធ',
                      badge: const AppBadge(
                        label: 'Admin',
                        variant: AppBadgeVariant.success,
                      ),
                      body: message,
                      time: timeStr,
                      unread: !_allRead,
                    );
                  },
                );
              },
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
      backgroundColor:
          unread ? AppColors.brandEmeraldTint.withValues(alpha: 0.4) : null,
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
                    if (badge != null) badge!,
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
