import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';

class ProfileSecurityScreen extends StatefulWidget {
  const ProfileSecurityScreen({super.key});

  @override
  State<ProfileSecurityScreen> createState() => _ProfileSecurityScreenState();
}

class _ProfileSecurityScreenState extends State<ProfileSecurityScreen> {
  bool _isKhmer = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('គណនី និងសុវត្ថិភាព'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard(
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 28,
                  backgroundColor: AppColors.brandEmeraldTint,
                  child: Text(
                    'ចត',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.brandEmeraldDark,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text('ចាន់ តារា', style: theme.textTheme.titleMedium),
                          const SizedBox(width: 8),
                          const AppBadge(
                            label: 'ម្ចាស់ហាង',
                            variant: AppBadgeVariant.success,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'ហាងសុខា មីនីម៉ាត · 012 888 101',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: const Text('កែសម្រួលព័ត៌មានផ្ទាល់ខ្លួន'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('កែសម្រួលព័ត៌មានផ្ទាល់ខ្លួន'),
                      ),
                    );
                  },
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.lock_outline),
                  title: const Text('ប្តូរពាក្យសម្ងាត់'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(AppRoutes.forgotPassword),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.translate),
                  title: const Text('ភាសាកម្មវិធី'),
                  trailing: Text(
                    _isKhmer ? 'ខ្មែរ / EN' : 'EN / ខ្មែរ',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: AppColors.brandEmeraldDark,
                    ),
                  ),
                  onTap: () => setState(() => _isKhmer = !_isKhmer),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.storefront_outlined),
                  title: const Text('ការកំណត់ហាង'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(AppRoutes.ownerSettings),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.support_agent_outlined),
                  title: const Text('ទាក់ទងក្រុមជំនួយ (Telegram)'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('បើក Telegram Support @StockKhSupport'),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          AppButton(
            label: 'ចាកចេញពីគណនី',
            variant: AppButtonVariant.danger,
            icon: Icons.logout,
            onPressed: () => context.go(AppRoutes.welcome),
          ),
        ],
      ),
    );
  }
}
