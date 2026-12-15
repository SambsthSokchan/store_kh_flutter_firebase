import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/services/firebase/auth_service.dart';
import '../../../core/services/firebase/firestore_models.dart';
import '../../../core/services/firebase/firestore_repositories.dart';
import '../../../core/services/firebase/session_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';

class ProfileSecurityScreen extends StatefulWidget {
  const ProfileSecurityScreen({super.key});

  @override
  State<ProfileSecurityScreen> createState() => _ProfileSecurityScreenState();
}

class _ProfileSecurityScreenState extends State<ProfileSecurityScreen> {
  final _session = SessionService();
  final _storeRepo = StoreRepository();
  AppUserProfile? _profile;
  bool _isKhmer = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final p = await _session.getCurrentProfile(refresh: true);
    if (mounted) setState(() => _profile = p);
  }

  String _initials(String name) {
    final t = name.trim();
    if (t.isEmpty) return 'ចត';
    return t.length >= 2 ? t.substring(0, 2).toUpperCase() : t;
  }

  String _roleLabel(UserRole role) {
    return switch (role) {
      UserRole.owner => 'ម្ចាស់ហាង',
      UserRole.stockKeeper => 'អ្នកគ្រប់គ្រងស្តុក',
      UserRole.salesStaff => 'បុគ្គលិកលក់',
      UserRole.superAdmin => 'Super Admin',
    };
  }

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
            child: _profile == null
                ? Row(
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
                  )
                : StreamBuilder<StoreSettings?>(
                    stream: _profile!.storeId != null
                        ? _storeRepo.watchStore(_profile!.storeId!)
                        : const Stream.empty(),
                    builder: (context, storeSnap) {
                      final storeName = storeSnap.data?.name;
                      final contact = (_profile!.phone.isNotEmpty
                              ? _profile!.phone
                              : _profile!.email) ??
                          '';
                      final sub = [
                        if (storeName != null && storeName.isNotEmpty) storeName,
                        if (contact.isNotEmpty) contact,
                      ].join(' · ');

                      return Row(
                        children: [
                          CircleAvatar(
                            radius: 28,
                            backgroundColor: AppColors.brandEmeraldTint,
                            child: Text(
                              _initials(_profile!.name),
                              style: const TextStyle(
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
                                    Flexible(
                                      child: Text(
                                        _profile!.name.isNotEmpty
                                            ? _profile!.name
                                            : 'គណនីរបស់ខ្ញុំ',
                                        style: theme.textTheme.titleMedium,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    AppBadge(
                                      label: _roleLabel(_profile!.role),
                                      variant: AppBadgeVariant.success,
                                    ),
                                  ],
                                ),
                                if (sub.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(sub, style: theme.textTheme.bodySmall),
                                ],
                              ],
                            ),
                          ),
                        ],
                      );
                    },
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
    );
  }
}
