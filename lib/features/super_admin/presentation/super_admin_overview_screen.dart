import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/services/firebase/auth_service.dart';
import '../../../core/services/firebase/firestore_models.dart';
import '../../../core/services/firebase/firestore_repositories.dart';
import '../../../core/services/firebase/session_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/widgets.dart';

class SuperAdminOverviewScreen extends StatelessWidget {
  const SuperAdminOverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final session = SessionService();
    final adminRepo = SuperAdminRepository();

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            const Icon(
              Icons.admin_panel_settings,
              color: AppColors.brandEmeraldDark,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Stock Kh Admin', style: theme.textTheme.titleMedium),
                  Text(
                    'អ្នកគ្រប់គ្រងប្រព័ន្ធ',
                    style: theme.textTheme.labelSmall,
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          const Padding(
            padding: EdgeInsets.only(right: 4),
            child: Center(
              child: AppBadge(
                label: 'ប្រព័ន្ធដំណើរការល្អ',
                variant: AppBadgeVariant.success,
                showDot: true,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: AppColors.statusUnpaid),
            tooltip: 'ចាកចេញពីគណនី',
            onPressed: () async {
              SessionService.clearCache();
              final auth = AuthService();
              if (auth.isFirebaseReady) {
                await auth.signOut();
              }
              if (context.mounted) {
                context.go(AppRoutes.welcome);
              }
            },
          ),
        ],
      ),
      body: !session.isFirebaseReady
          ? _buildBody(context, const [], const [])
          : StreamBuilder<List<StoreSettings>>(
              stream: adminRepo.watchAllStores(),
              builder: (context, storeSnap) {
                final stores = storeSnap.data ?? const <StoreSettings>[];
                return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: adminRepo.watchUpgradeRequests(),
                  builder: (context, reqSnap) {
                    final reqDocs = reqSnap.data?.docs ?? const [];
                    return _buildBody(context, stores, reqDocs);
                  },
                );
              },
            ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    List<StoreSettings> stores,
    List<QueryDocumentSnapshot<Map<String, dynamic>>> reqDocs,
  ) {
    final theme = Theme.of(context);
    final paidStores = stores.where(
      (s) => s.planStatus == 'starter' || s.planStatus == 'pro',
    );
    final paidPct = stores.isEmpty
        ? '0%'
        : '${((paidStores.length / stores.length) * 100).toStringAsFixed(1)}%';
    final mrrUsd = stores.fold<double>(0, (sum, s) {
      if (s.planStatus == 'pro') return sum + 18;
      if (s.planStatus == 'starter') return sum + 6;
      return sum;
    });
    final pendingReqs = reqDocs
        .where((d) => (d.data()['status'] as String?) == 'pending')
        .toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.32,
          children: [
            _AdminKpiCard(
              title: 'ហាងចុះឈ្មោះសរុប',
              icon: Icons.store_outlined,
              value: '${stores.length}',
              subtitle: 'ហាងសរុបក្នុងប្រព័ន្ធ',
            ),
            _AdminKpiCard(
              title: 'គម្រោងបង់ប្រាក់',
              badge: AppBadge(label: paidPct, variant: AppBadgeVariant.success),
              value: '${paidStores.length}',
              subtitle: 'Starter & Pro',
            ),
            _AdminKpiCard(
              title: 'ចំណូលប្រចាំខែ (MRR)',
              badge: const AppBadge(
                label: 'MRR',
                variant: AppBadgeVariant.success,
              ),
              value: CurrencyFormatter.formatUsd(mrrUsd),
              subtitle: CurrencyFormatter.formatKhrFromUsd(mrrUsd),
            ),
            _AdminKpiCard(
              title: 'បង្កាន់ដៃរង់ចាំអនុម័ត',
              badge: AppBadge(
                label: pendingReqs.isEmpty ? 'ធម្មតា' : 'បន្ទាន់',
                variant: pendingReqs.isEmpty
                    ? AppBadgeVariant.neutral
                    : AppBadgeVariant.error,
              ),
              value: '${pendingReqs.length}',
              subtitle: 'ត្រូវពិនិត្យផ្ទៀងផ្ទាត់',
              onTap: () => context.go(AppRoutes.superAdminApprovals),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('សំណើដំឡើងគម្រោងថ្មីៗ', style: theme.textTheme.titleMedium),
            TextButton(
              onPressed: () => context.go(AppRoutes.superAdminApprovals),
              child: Text('មើលទាំង ${pendingReqs.length}'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (pendingReqs.isEmpty)
          AppCard(
            child: Text(
              'មិនទាន់មានសំណើដំឡើងគម្រោងរង់ចាំអនុម័តទេ។',
              style: theme.textTheme.bodySmall,
            ),
          )
        else
          ...pendingReqs.take(5).map((doc) {
            final data = doc.data();
            final storeName = (data['storeName'] as String?) ?? doc.id;
            final plan = (data['plan'] as String?) ?? 'Pro';
            final amount = ((data['amountUsd'] as num?) ?? 18).toDouble();
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                onTap: () => context.go(AppRoutes.superAdminApprovals),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(storeName, style: theme.textTheme.titleMedium),
                          const SizedBox(height: 4),
                          Text(
                            '$plan · ${CurrencyFormatter.formatUsd(amount)} / ${CurrencyFormatter.formatKhrFromUsd(amount)}',
                            style: AppTheme.tabular(theme.textTheme.bodySmall),
                          ),
                        ],
                      ),
                    ),
                    const AppBadge(
                      label: 'ពិនិត្យបង្កាន់ដៃ',
                      variant: AppBadgeVariant.warning,
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}

class _AdminKpiCard extends StatelessWidget {
  const _AdminKpiCard({
    required this.title,
    required this.value,
    required this.subtitle,
    this.icon,
    this.badge,
    this.onTap,
  });

  final String title;
  final String value;
  final String subtitle;
  final IconData? icon;
  final Widget? badge;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.labelMedium,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (badge != null)
                badge!
              else if (icon != null)
                Icon(icon, size: 18, color: AppColors.brandEmeraldDark),
            ],
          ),
          Text(
            value,
            style: AppTheme.tabular(
              theme.textTheme.headlineMedium,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(subtitle, style: AppTheme.tabular(theme.textTheme.labelSmall)),
        ],
      ),
    );
  }
}
