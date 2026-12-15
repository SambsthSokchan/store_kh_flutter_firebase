import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/services/firebase/firestore_models.dart';
import '../../../core/services/firebase/firestore_repositories.dart';
import '../../../core/services/firebase/session_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';
import 'modals/add_staff_modal.dart';
import 'modals/upgrade_plan_modal.dart';

class StaffManagementScreen extends StatefulWidget {
  const StaffManagementScreen({super.key});

  @override
  State<StaffManagementScreen> createState() => _StaffManagementScreenState();
}

class _StaffManagementScreenState extends State<StaffManagementScreen> {
  final _session = SessionService();
  final _storeRepo = StoreRepository();
  String? _storeId;

  @override
  void initState() {
    super.initState();
    _loadStore();
  }

  Future<void> _loadStore() async {
    final id = await _session.getStoreId();
    if (mounted) setState(() => _storeId = id);
  }

  Future<void> _editStoreCode(String currentCode) async {
    if (_storeId == null || !_session.isFirebaseReady) return;
    final newCode = await showDialog<String>(
      context: context,
      builder: (_) => _StoreCodeDialog(initialCode: currentCode),
    );

    if (newCode == null || newCode.isEmpty) return;
    final formatted = newCode.toUpperCase();
    await FirebaseFirestore.instance
        .collection('stores')
        .doc(_storeId)
        .update({'storeCode': formatted});
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('បានកំណត់លេខកូដហាង: $formatted')),
    );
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
        title: const Text('គ្រប់គ្រងបុគ្គលិក'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showAddStaffModal(context),
        backgroundColor: AppColors.brandEmerald,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add_outlined),
        label: const Text('+ បន្ថែមបុគ្គលិកថ្មី'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
        children: [
          if (_storeId != null && _session.isFirebaseReady)
            StreamBuilder<StoreSettings?>(
              stream: _storeRepo.watchStore(_storeId!),
              builder: (context, snapshot) {
                final storeCode = snapshot.data?.storeCode;
                final displayCode = (storeCode != null && storeCode.isNotEmpty)
                    ? storeCode
                    : _storeId!;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: AppCard(
                    child: Row(
                      children: [
                        const Icon(
                          Icons.storefront_outlined,
                          color: AppColors.brandEmeraldDark,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'លេខកូដហាង (Store Code)',
                                style: theme.textTheme.labelSmall,
                              ),
                              SelectableText(
                                displayCode,
                                style: theme.textTheme.titleMedium,
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.edit_outlined, size: 20),
                          tooltip: 'កំណត់លេខកូដហាង',
                          onPressed: () => _editStoreCode(displayCode),
                        ),
                        IconButton(
                          icon: const Icon(Icons.copy_outlined, size: 20),
                          tooltip: 'ចម្លងលេខកូដហាង',
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: displayCode));
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('បានចម្លងលេខកូដហាង: $displayCode'),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          AppCard(
            backgroundColor: AppColors.brandEmeraldTint,
            borderColor: AppColors.brandEmerald.withValues(alpha: 0.3),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'បុគ្គលិកបច្ចុប្បន្ន: 2 / 3 នាក់ (គម្រោង Starter)',
                    style: theme.textTheme.labelLarge,
                  ),
                ),
                TextButton(
                  onPressed: () => showUpgradePlanModal(context),
                  child: const Text('ដំឡើងគម្រោង'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (_storeId == null || !_session.isFirebaseReady)
            ...[
              ('ចត', 'ចាន់ តារា', '+855 12 888 101', 'ម្ចាស់ហាង', AppBadgeVariant.success),
              ('វស', 'វណ្ណា សុខ', '+855 12 888 202', 'អ្នកគ្រប់គ្រងស្តុក', AppBadgeVariant.info),
              ('សភ', 'សុភា លី', '+855 12 888 303', 'បុគ្គលិកលក់', AppBadgeVariant.neutral),
            ].map((s) => _buildStaffCard(theme, s.$1, s.$2, s.$3, s.$4, s.$5))
          else
            StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .where('storeId', isEqualTo: _storeId)
                  .snapshots(),
              builder: (context, snapshot) {
                final docs = snapshot.data?.docs ?? const [];
                if (docs.isEmpty) {
                  return AppCard(
                    child: Text(
                      'មិនទាន់មានបុគ្គលិកផ្សេងទៀតទេ។ ចែករំលែកលេខកូដហាងខាងលើ ឬចុច "+ បន្ថែមបុគ្គលិកថ្មី"។',
                      style: theme.textTheme.bodySmall,
                    ),
                  );
                }
                return Column(
                  children: docs.map((doc) {
                    final u = AppUserProfile.fromDoc(doc);
                    final initials = u.name.trim().length >= 2
                        ? u.name.trim().substring(0, 2).toUpperCase()
                        : (u.name.isEmpty ? 'U' : u.name);
                    final contact =
                        u.phone.isNotEmpty ? u.phone : (u.email ?? '');
                    final (roleLabel, variant) = switch (u.role) {
                      UserRole.owner => ('ម្ចាស់ហាង', AppBadgeVariant.success),
                      UserRole.stockKeeper => (
                          'អ្នកគ្រប់គ្រងស្តុក',
                          AppBadgeVariant.info,
                        ),
                      UserRole.salesStaff => (
                          'បុគ្គលិកលក់',
                          AppBadgeVariant.neutral,
                        ),
                      UserRole.superAdmin => (
                          'Super Admin',
                          AppBadgeVariant.warning,
                        ),
                    };
                    return _buildStaffCard(
                      theme,
                      initials,
                      u.name.isEmpty ? 'គណនី' : u.name,
                      contact,
                      roleLabel,
                      variant,
                      onEdit: () => _editStaffRole(u),
                    );
                  }).toList(),
                );
              },
            ),
        ],
      ),
    );
  }

  Future<void> _editStaffRole(AppUserProfile user) async {
    if (user.role == UserRole.owner || !_session.isFirebaseReady) {
      showAddStaffModal(context);
      return;
    }
    final picked = await showDialog<UserRole>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text('កំណត់តួនាទី: ${user.name}'),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.of(ctx).pop(UserRole.salesStaff),
            child: const ListTile(
              leading: Icon(Icons.point_of_sale),
              title: Text('បុគ្គលិកលក់ (Sales Staff)'),
            ),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.of(ctx).pop(UserRole.stockKeeper),
            child: const ListTile(
              leading: Icon(Icons.warehouse_outlined),
              title: Text('អ្នកគ្រប់គ្រងស្តុក (Stock Keeper)'),
            ),
          ),
        ],
      ),
    );
    if (picked == null || picked == user.role) return;
    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .update({'role': picked.value});
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('បានផ្លាស់ប្តូរតួនាទីបុគ្គលិក')),
    );
  }

  Widget _buildStaffCard(
    ThemeData theme,
    String initials,
    String name,
    String contact,
    String roleLabel,
    AppBadgeVariant variant, {
    VoidCallback? onEdit,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: AppColors.lightSurfaceVariant,
              child: Text(
                initials,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: theme.textTheme.titleMedium),
                  if (contact.isNotEmpty)
                    Text(contact, style: theme.textTheme.bodySmall),
                  const SizedBox(height: 6),
                  AppBadge(label: roleLabel, variant: variant),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: onEdit ?? () => showAddStaffModal(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _StoreCodeDialog extends StatefulWidget {
  const _StoreCodeDialog({required this.initialCode});

  final String initialCode;

  @override
  State<_StoreCodeDialog> createState() => _StoreCodeDialogState();
}

class _StoreCodeDialogState extends State<_StoreCodeDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialCode);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('កំណត់លេខកូដហាង (Store Code)'),
      content: TextField(
        controller: _controller,
        textCapitalization: TextCapitalization.characters,
        decoration: const InputDecoration(
          hintText: 'ឧ. SBSC01 ឬ ST-104',
          border: OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('បោះបង់'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
          child: const Text('រក្សាទុក'),
        ),
      ],
    );
  }
}
