import 'package:material_ui/material_ui.dart';

import '../../../core/services/firebase/firestore_models.dart';
import '../../../core/services/firebase/firestore_repositories.dart';
import '../../../core/services/firebase/session_service.dart';
import '../../../core/widgets/widgets.dart';
import 'modals/store_action_modal.dart';

class SuperAdminAllStoresScreen extends StatefulWidget {
  const SuperAdminAllStoresScreen({super.key});

  @override
  State<SuperAdminAllStoresScreen> createState() =>
      _SuperAdminAllStoresScreenState();
}

class _SuperAdminAllStoresScreenState extends State<SuperAdminAllStoresScreen> {
  final _session = SessionService();
  final _adminRepo = SuperAdminRepository();
  String _planFilter = 'all';

  static const _demoStores = [
    StoreSettings(
      id: 'ST-104',
      name: 'ហាងសុខា មីនីម៉ាត',
      phone: '+855 12 345 678',
      address: 'ភ្នំពេញ',
      planStatus: 'pro',
    ),
    StoreSettings(
      id: 'ST-105',
      name: 'ហាងម៉ូតដារ៉ា',
      phone: '+855 98 221 440',
      address: 'ភ្នំពេញ',
      planStatus: 'starter',
    ),
    StoreSettings(
      id: 'ST-106',
      name: 'ផ្សារទំនើបកោះពេជ្រ',
      phone: '+855 17 554 312',
      address: 'ភ្នំពេញ',
      planStatus: 'trial',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ហាងទាំងអស់')),
      body: !_session.isFirebaseReady
          ? _buildList(context, _demoStores)
          : StreamBuilder<List<StoreSettings>>(
              stream: _adminRepo.watchAllStores(),
              builder: (context, snapshot) {
                final stores = snapshot.data ?? const <StoreSettings>[];
                return _buildList(context, stores);
              },
            ),
    );
  }

  Widget _buildList(BuildContext context, List<StoreSettings> stores) {
    final theme = Theme.of(context);
    final filtered = stores.where((s) {
      if (_planFilter == 'all') return true;
      return s.planStatus.toLowerCase() == _planFilter;
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'សរុប ${stores.length} ហាងក្នុងប្រព័ន្ធ',
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        const AppInputField(
          hintText: 'ស្វែងរកឈ្មោះហាង ឬលេខទូរស័ព្ទ...',
          prefixIcon: Icon(Icons.search),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ('ទាំងអស់', 'all'),
              ('Trial', 'trial'),
              ('Starter', 'starter'),
              ('Pro', 'pro'),
            ].map((f) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(f.$1),
                  selected: _planFilter == f.$2,
                  onSelected: (_) => setState(() => _planFilter = f.$2),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 14),
        ...filtered.map(
          (s) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s.name, style: theme.textTheme.titleMedium),
                            Text(s.phone, style: theme.textTheme.bodySmall),
                          ],
                        ),
                      ),
                      Row(
                        children: [
                          AppBadge(
                            label: s.planStatus.toUpperCase(),
                            variant: AppBadgeVariant.info,
                          ),
                          const SizedBox(width: 6),
                          AppBadge(
                            label: s.planStatus == 'trial' ? 'សាកល្បង' : 'សកម្ម',
                            variant: s.planStatus == 'trial'
                                ? AppBadgeVariant.warning
                                : AppBadgeVariant.success,
                          ),
                        ],
                      ),
                    ],
                  ),
                  const Divider(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('លេខកូដ: ${s.id}', style: theme.textTheme.bodySmall),
                      Text(
                        'អត្រា: \$1 = ${s.exchangeRate.round()} ៛',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          label: 'ពន្យារសាកល្បង',
                          variant: AppButtonVariant.secondary,
                          height: 40,
                          onPressed: () => showStoreActionModal(
                            context,
                            storeName: s.name,
                            initialSuspend: false,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: AppButton(
                          label: 'ផ្អាកហាង',
                          variant: AppButtonVariant.danger,
                          height: 40,
                          onPressed: () => showStoreActionModal(
                            context,
                            storeName: s.name,
                            initialSuspend: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
