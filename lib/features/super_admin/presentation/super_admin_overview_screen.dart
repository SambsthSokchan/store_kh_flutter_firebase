import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/services/firebase/auth_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/widgets.dart';

class SuperAdminOverviewScreen extends StatelessWidget {
  const SuperAdminOverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            const Icon(
              Icons.admin_panel_settings,
              color: AppColors.darkPrimary,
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
            icon: const Icon(Icons.logout, color: AppColors.darkError),
            tooltip: 'ចាកចេញពីគណនី',
            onPressed: () async {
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
      body: ListView(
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
                value: '128',
                subtitle: 'ហាងសរុបក្នុងប្រព័ន្ធ',
              ),
              _AdminKpiCard(
                title: 'គម្រោងបង់ប្រាក់',
                badge: const AppBadge(
                  label: '32.8%',
                  variant: AppBadgeVariant.success,
                ),
                value: '42',
                subtitle: 'Starter & Pro',
              ),
              _AdminKpiCard(
                title: 'ចំណូលប្រចាំខែ (MRR)',
                badge: const AppBadge(
                  label: '+18.2%',
                  variant: AppBadgeVariant.success,
                ),
                value: CurrencyFormatter.formatUsd(486),
                subtitle: CurrencyFormatter.formatKhrFromUsd(486),
              ),
              _AdminKpiCard(
                title: 'បង្កាន់ដៃរង់ចាំអនុម័ត',
                badge: const AppBadge(
                  label: 'បន្ទាន់',
                  variant: AppBadgeVariant.error,
                ),
                value: '5',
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
                child: const Text('មើលទាំង 5'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...[
            ('ហាងសុខា មីនីម៉ាត', 'Pro \$18 · \$18.00 / 73,800 ៛'),
            ('ហាងម៉ូតដារ៉ា', 'Starter \$6 · \$6.00 / 24,600 ៛'),
            ('កាហ្វេបឹងកេងកង', 'Pro \$18 · \$18.00 / 73,800 ៛'),
          ].map(
            (r) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                onTap: () => context.go(AppRoutes.superAdminApprovals),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(r.$1, style: theme.textTheme.titleMedium),
                          const SizedBox(height: 4),
                          Text(
                            r.$2,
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
            ),
          ),
        ],
      ),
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
                Icon(icon, size: 18, color: AppColors.darkPrimary),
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
