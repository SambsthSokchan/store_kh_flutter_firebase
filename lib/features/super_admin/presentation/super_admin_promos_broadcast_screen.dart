import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/services/firebase/firestore_repositories.dart';
import '../../../core/services/firebase/session_service.dart';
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
  final _session = SessionService();
  final _adminRepo = SuperAdminRepository();
  final _messageController = TextEditingController(
    text:
        'ប្រព័ន្ធនឹងធ្វើបច្ចុប្បន្នភាពមុខងារ KHQR ថ្មីនៅម៉ោង ១១:០០ យប់នេះ។ សូមអរគុណ!',
  );
  bool _isSending = false;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _broadcast() async {
    final msg = _messageController.text.trim();
    if (msg.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('សូមបញ្ចូលសារជូនដំណឹង')),
      );
      return;
    }

    setState(() => _isSending = true);
    try {
      if (_session.isFirebaseReady) {
        await _adminRepo.sendAnnouncement(msg);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('បានផ្សាយសេចក្តីជូនដំណឹងទៅគ្រប់ហាងទាំងអស់'),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('បរាជ័យ: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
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
          if (!_session.isFirebaseReady)
            ..._buildPromoCards(theme, const [
              ('STARTUP2026', '48/100', 'ឥតគិតថ្លៃ Pro 3 ខែ'),
              ('KHMERNEWYEAR', '15/50', 'បញ្ចុះ 50% Starter'),
            ])
          else
            StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _adminRepo.watchPromos(),
              builder: (context, snapshot) {
                final docs = snapshot.data?.docs ?? const [];
                if (docs.isEmpty) {
                  return AppCard(
                    child: Text(
                      'មិនទាន់មានកូដប្រូម៉ូសិនទេ។ ចុច "+ បង្កើតកូដថ្មី" ដើម្បីបង្កើត។',
                      style: theme.textTheme.bodySmall,
                    ),
                  );
                }
                final items = docs.map((d) {
                  final data = d.data();
                  final code = (data['code'] as String?) ?? d.id;
                  final used = (data['usedCount'] as int?) ?? 0;
                  final max = (data['maxUses'] as int?) ?? 100;
                  final plan = (data['plan'] as String?) ?? 'Pro';
                  final val = data['value'] ?? 0;
                  final type = (data['discountType'] as String?) ?? 'percent';
                  final desc = type == 'months'
                      ? 'ឥតគិតថ្លៃ $plan $val ខែ'
                      : 'បញ្ចុះ $val% $plan';
                  return (code, '$used/$max', desc);
                }).toList();
                return Column(children: _buildPromoCards(theme, items));
              },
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
            backgroundColor: AppColors.lightSurfaceVariant,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.campaign, color: AppColors.statusPending),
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
            isLoading: _isSending,
            onPressed: _broadcast,
          ),
        ],
      ),
    );
  }

  List<Widget> _buildPromoCards(
    ThemeData theme,
    List<(String, String, String)> promos,
  ) {
    return promos
        .map(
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
        )
        .toList();
  }
}
