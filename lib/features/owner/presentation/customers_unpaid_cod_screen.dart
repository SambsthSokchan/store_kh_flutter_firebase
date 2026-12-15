import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/services/firebase/firestore_repositories.dart';
import '../../../core/services/firebase/session_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/widgets.dart';
import '../../sales_staff/presentation/modals/quick_add_customer_modal.dart';

class CustomersUnpaidCodScreen extends StatefulWidget {
  const CustomersUnpaidCodScreen({super.key});

  @override
  State<CustomersUnpaidCodScreen> createState() =>
      _CustomersUnpaidCodScreenState();
}

class _CustomersUnpaidCodScreenState extends State<CustomersUnpaidCodScreen> {
  final _session = SessionService();
  final _customerRepo = CustomerRepository();
  String? _storeId;
  String _tab = 'cod';

  @override
  void initState() {
    super.initState();
    _loadStore();
  }

  Future<void> _loadStore() async {
    final id = await _session.getStoreId();
    if (mounted) setState(() => _storeId = id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('អតិថិជន និង COD'),
        actions: [
          TextButton.icon(
            onPressed: () => showQuickAddCustomerModal(context),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('+ បន្ថែមអតិថិជន'),
          ),
        ],
      ),
      body: _storeId == null || !_session.isFirebaseReady
          ? _buildBody(context, const [])
          : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _customerRepo.watchCustomers(_storeId!),
              builder: (context, snapshot) {
                final docs = snapshot.data?.docs ?? const [];
                final customers = docs.map((d) {
                  final data = d.data();
                  return (
                    name: (data['name'] as String?) ?? 'អតិថិជន',
                    subtitle: (data['phone'] as String?) ?? '',
                    codUsd: ((data['unpaidCodUsd'] as num?) ?? 0).toDouble(),
                  );
                }).toList();
                return _buildBody(context, customers);
              },
            ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    List<({String name, String subtitle, double codUsd})> customers,
  ) {
    final theme = Theme.of(context);
    final codCustomers = customers.where((c) => c.codUsd > 0).toList();
    final totalCod = codCustomers.fold<double>(0, (s, c) => s + c.codUsd);
    final displayed = _tab == 'cod' ? codCustomers : customers;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            ChoiceChip(
              label: Text('ទាំងអស់ (${customers.length})'),
              selected: _tab == 'all',
              onSelected: (_) => setState(() => _tab = 'all'),
            ),
            const SizedBox(width: 8),
            ChoiceChip(
              label: Text('មិនទាន់បង់ប្រាក់ / COD (${codCustomers.length})'),
              selected: _tab == 'cod',
              onSelected: (_) => setState(() => _tab = 'cod'),
            ),
          ],
        ),
        const SizedBox(height: 14),
        AppCard(
          backgroundColor: AppColors.statusUnpaidTint,
          borderColor: AppColors.statusUnpaid.withValues(alpha: 0.3),
          child: Row(
            children: [
              const Icon(
                Icons.account_balance_wallet_outlined,
                color: AppColors.statusUnpaid,
                size: 32,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ប្រាក់ COD រង់ចាំទទួលសរុប',
                      style: theme.textTheme.labelMedium,
                    ),
                    Text(
                      '${CurrencyFormatter.formatUsd(totalCod)} / ${CurrencyFormatter.formatKhrFromUsd(totalCod)}',
                      style: AppTheme.tabular(
                        theme.textTheme.titleLarge,
                        color: AppColors.statusUnpaid,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '(អតិថិជន ${codCustomers.length} នាក់)',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (displayed.isEmpty)
          AppCard(
            child: Text(
              'មិនទាន់មានអតិថិជនទេ។ ចុច "+ បន្ថែមអតិថិជន" ដើម្បីបន្ថែមអតិថិជនថ្មី។',
              style: theme.textTheme.bodySmall,
            ),
          )
        else
          ...displayed.map(
            (c) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                onTap: () => context.push(AppRoutes.salesStaffCustomer),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(c.name, style: theme.textTheme.titleMedium),
                            if (c.subtitle.isNotEmpty)
                              Text(
                                c.subtitle,
                                style: theme.textTheme.bodySmall,
                              ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              CurrencyFormatter.formatUsd(c.codUsd),
                              style: AppTheme.tabular(
                                theme.textTheme.titleMedium,
                                color: c.codUsd > 0
                                    ? AppColors.statusUnpaid
                                    : AppColors.brandEmeraldDark,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              CurrencyFormatter.formatKhrFromUsd(c.codUsd),
                              style: AppTheme.tabular(
                                theme.textTheme.labelSmall,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: AppButton(
                            label: 'ទូរស័ព្ទ',
                            icon: Icons.call_outlined,
                            variant: AppButtonVariant.outline,
                            height: 40,
                            onPressed: () {},
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: AppButton(
                            label: 'Telegram',
                            icon: Icons.send_outlined,
                            variant: AppButtonVariant.secondary,
                            height: 40,
                            onPressed: () {},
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
