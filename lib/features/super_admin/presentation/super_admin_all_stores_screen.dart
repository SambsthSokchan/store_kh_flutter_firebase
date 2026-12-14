import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/widgets.dart';
import 'modals/store_action_modal.dart';

class SuperAdminAllStoresScreen extends StatefulWidget {
  const SuperAdminAllStoresScreen({super.key});

  @override
  State<SuperAdminAllStoresScreen> createState() =>
      _SuperAdminAllStoresScreenState();
}

class _SuperAdminAllStoresScreenState extends State<SuperAdminAllStoresScreen> {
  String _planFilter = 'all';

  static const _stores = [
    (
      name: 'ហាងសុខា មីនីម៉ាត',
      phone: '+855 12 345 678',
      plan: 'Pro',
      status: 'សកម្ម',
      statusVariant: AppBadgeVariant.success,
      sku: '142 / គ្មានដែនកំណត់',
      staff: '6 / 15',
    ),
    (
      name: 'ហាងម៉ូតដារ៉ា',
      phone: '+855 98 221 440',
      plan: 'Starter',
      status: 'សកម្ម',
      statusVariant: AppBadgeVariant.success,
      sku: '240 / 300',
      staff: '2 / 3',
    ),
    (
      name: 'ផ្សារទំនើបកោះពេជ្រ',
      phone: '+855 17 554 312',
      plan: 'Free',
      status: 'សាកល្បង',
      statusVariant: AppBadgeVariant.warning,
      sku: '45 / 50',
      staff: '1 / 1',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filtered = _stores.where((s) {
      if (_planFilter == 'all') return true;
      return s.plan.toLowerCase() == _planFilter;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('ហាងទាំងអស់')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'សរុប 128 • សកម្ម 103 • សាកល្បង 20 • ផ្អាក 5',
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
              children:
                  [
                    ('ទាំងអស់', 'all'),
                    ('Free', 'free'),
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
                              label: s.plan,
                              variant: AppBadgeVariant.info,
                            ),
                            const SizedBox(width: 6),
                            AppBadge(label: s.status, variant: s.statusVariant),
                          ],
                        ),
                      ],
                    ),
                    const Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'ទំនិញ (SKU): ${s.sku}',
                          style: theme.textTheme.bodySmall,
                        ),
                        Text(
                          'បុគ្គលិក: ${s.staff}',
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
      ),
    );
  }
}
