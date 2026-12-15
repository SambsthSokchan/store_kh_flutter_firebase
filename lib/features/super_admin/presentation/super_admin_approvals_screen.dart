import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/services/firebase/firestore_repositories.dart';
import '../../../core/services/firebase/session_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/widgets.dart';

class SuperAdminApprovalsScreen extends StatefulWidget {
  const SuperAdminApprovalsScreen({super.key});

  @override
  State<SuperAdminApprovalsScreen> createState() =>
      _SuperAdminApprovalsScreenState();
}

class _SuperAdminApprovalsScreenState extends State<SuperAdminApprovalsScreen> {
  final _session = SessionService();
  final _adminRepo = SuperAdminRepository();
  String _tab = 'pending';
  int _durationDays = 30;
  String? _rejectReason;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('អនុម័តបង្កាន់ដៃ')),
      body: !_session.isFirebaseReady
          ? _buildBody(context, const [])
          : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _adminRepo.watchUpgradeRequests(),
              builder: (context, snapshot) {
                final docs = snapshot.data?.docs ?? const [];
                return _buildBody(context, docs);
              },
            ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    final theme = Theme.of(context);
    final pendingCount =
        docs.where((d) => (d.data()['status'] as String?) == 'pending').length;
    final approvedCount =
        docs.where((d) => (d.data()['status'] as String?) == 'approved').length;
    final rejectedCount =
        docs.where((d) => (d.data()['status'] as String?) == 'rejected').length;

    final filtered = docs
        .where((d) => ((d.data()['status'] as String?) ?? 'pending') == _tab)
        .toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ChoiceChip(
                label: Text('រង់ចាំ ($pendingCount)'),
                selected: _tab == 'pending',
                onSelected: (_) => setState(() => _tab = 'pending'),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: Text('បានអនុម័ត ($approvedCount)'),
                selected: _tab == 'approved',
                onSelected: (_) => setState(() => _tab = 'approved'),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: Text('បានបដិសេធ ($rejectedCount)'),
                selected: _tab == 'rejected',
                onSelected: (_) => setState(() => _tab = 'rejected'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (filtered.isEmpty)
          AppCard(
            child: Text(
              'មិនទាន់មានសំណើដំឡើងគម្រោងនៅក្នុងផ្នែកនេះទេ។',
              style: theme.textTheme.bodySmall,
            ),
          )
        else
          ...filtered.map((doc) {
            final data = doc.data();
            final storeId = (data['storeId'] as String?) ?? '';
            final storeName = (data['storeName'] as String?) ?? storeId;
            final phone = (data['phone'] as String?) ?? '';
            final plan = (data['plan'] as String?) ?? 'pro';
            final amount = ((data['amountUsd'] as num?) ?? 18).toDouble();

            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(storeName, style: theme.textTheme.titleMedium),
                            Text(
                              '#$storeId${phone.isNotEmpty ? ' · $phone' : ''}',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                        AppBadge(
                          label: _tab == 'approved'
                              ? 'បានអនុម័ត'
                              : _tab == 'rejected'
                                  ? 'បានបដិសេធ'
                                  : 'រង់ចាំ',
                          variant: _tab == 'approved'
                              ? AppBadgeVariant.success
                              : _tab == 'rejected'
                                  ? AppBadgeVariant.error
                                  : AppBadgeVariant.warning,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${plan.toUpperCase()} — ${CurrencyFormatter.formatUsd(amount)} / ${CurrencyFormatter.formatKhrFromUsd(amount)}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: AppColors.brandEmeraldDark,
                      ),
                    ),
                    if (_tab == 'pending') ...[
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
                                onSelected: (_) =>
                                    setState(() => _durationDays = d),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 14),
                      AppButton(
                        label: 'អនុម័ត និងដំណើរការ',
                        icon: Icons.verified_outlined,
                        onPressed: () async {
                          await _adminRepo.reviewUpgradeRequest(
                            reqId: doc.id,
                            storeId: storeId,
                            approve: true,
                            plan: plan.toLowerCase(),
                          );
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('បានអនុម័តគម្រោងរួចរាល់'),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'មូលហេតុបដិសេធរហ័ស',
                        style: theme.textTheme.labelMedium,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          'ទឹកប្រាក់មិនត្រឹមត្រូវ',
                          'រូបភាពមិនច្បាស់',
                          'លេខយោងស្ទួន',
                        ].map((r) {
                          return ChoiceChip(
                            label: Text(r),
                            selected: _rejectReason == r,
                            onSelected: (_) =>
                                setState(() => _rejectReason = r),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 10),
                      AppButton(
                        label: 'បដិសេធ',
                        variant: AppButtonVariant.danger,
                        onPressed: () async {
                          await _adminRepo.reviewUpgradeRequest(
                            reqId: doc.id,
                            storeId: storeId,
                            approve: false,
                            plan: plan.toLowerCase(),
                            rejectReason: _rejectReason,
                          );
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('បានបដិសេធបង្កាន់ដៃ')),
                          );
                        },
                      ),
                    ],
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}
