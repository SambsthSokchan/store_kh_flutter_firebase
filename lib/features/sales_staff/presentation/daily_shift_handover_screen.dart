import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/services/firebase/firestore_models.dart';
import '../../../core/services/firebase/firestore_repositories.dart';
import '../../../core/services/firebase/session_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/widgets.dart';
import 'modals/confirm_handover_modal.dart';

class DailyShiftHandoverScreen extends StatefulWidget {
  const DailyShiftHandoverScreen({super.key});

  @override
  State<DailyShiftHandoverScreen> createState() =>
      _DailyShiftHandoverScreenState();
}

class _DailyShiftHandoverScreenState extends State<DailyShiftHandoverScreen> {
  final _session = SessionService();
  final _orderRepo = OrderRepository();
  final _noteController = TextEditingController();
  AppUserProfile? _profile;
  bool _loadingProfile = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final p = await _session.getCurrentProfile(refresh: true);
      if (mounted) {
        setState(() {
          _profile = p;
          _loadingProfile = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingProfile = false);
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  String _initials(String name) {
    final t = name.trim();
    if (t.isEmpty) return 'បល';
    return t.length >= 2 ? t.substring(0, 2).toUpperCase() : t;
  }

  @override
  Widget build(BuildContext context) {
    if (_loadingProfile) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.pop(),
          ),
          title: const Text('សង្ខេបប្រាក់លក់ប្រចាំថ្ងៃ'),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final staffName = _profile?.name.isNotEmpty == true
        ? _profile!.name
        : 'បុគ្គលិកលក់';
    final storeId = _profile?.storeId;
    if (storeId == null || storeId.isEmpty || !_session.isFirebaseReady) {
      return _buildBody(
        context: context,
        staffName: staffName,
        totalOrders: 0,
        cashCount: 0,
        cashUsd: 0.0,
        khqrCount: 0,
        khqrUsd: 0.0,
        codCount: 0,
        codUsd: 0.0,
      );
    }

    return StreamBuilder<List<OrderModel>>(
      stream: _orderRepo.watchOrders(storeId),
      builder: (context, snapshot) {
        final orders = snapshot.data ?? const <OrderModel>[];
        final cashOrders =
            orders.where((o) => o.paymentMethod == 'សាច់ប្រាក់' || o.paymentMethod == 'Cash');
        final khqrOrders = orders.where((o) => o.paymentMethod == 'KHQR');
        final codOrders = orders.where((o) => o.paymentMethod == 'COD');

        return _buildBody(
          context: context,
          staffName: staffName,
          totalOrders: orders.length,
          cashCount: cashOrders.length,
          cashUsd: cashOrders.fold(0.0, (s, o) => s + o.totalUsd),
          khqrCount: khqrOrders.length,
          khqrUsd: khqrOrders.fold(0.0, (s, o) => s + o.totalUsd),
          codCount: codOrders.length,
          codUsd: codOrders.fold(0.0, (s, o) => s + o.totalUsd),
        );
      },
    );
  }

  Widget _buildBody({
    required BuildContext context,
    required String staffName,
    required int totalOrders,
    required int cashCount,
    required double cashUsd,
    required int khqrCount,
    required double khqrUsd,
    required int codCount,
    required double codUsd,
  }) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('សង្ខេបប្រាក់លក់ប្រចាំថ្ងៃ'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard(
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppColors.brandEmeraldTint,
                  child: Text(
                    _initials(staffName),
                    style: const TextStyle(
                      color: AppColors.brandEmeraldDark,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(staffName, style: theme.textTheme.titleMedium),
                      Text('បុគ្គលិកលក់', style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
                AppBadge(
                  label: '$totalOrders ការបញ្ជាទិញ',
                  variant: AppBadgeVariant.success,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            backgroundColor: AppColors.brandEmeraldTint,
            borderColor: AppColors.brandEmerald.withValues(alpha: 0.35),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'ប្រាក់សាច់ត្រូវប្រគល់ជូនម្ចាស់ហាង',
                      style: theme.textTheme.labelLarge,
                    ),
                    const Icon(
                      Icons.payments_outlined,
                      color: AppColors.brandEmeraldDark,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  CurrencyFormatter.formatUsd(cashUsd),
                  style: AppTheme.tabular(
                    theme.textTheme.headlineLarge,
                    color: AppColors.brandEmeraldDark,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  CurrencyFormatter.formatKhrFromUsd(cashUsd),
                  style: AppTheme.tabular(theme.textTheme.titleMedium),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text('បែងចែកតាមវិធីទូទាត់', style: theme.textTheme.titleMedium),
          const SizedBox(height: 10),
          ...[
            ('សាច់ប្រាក់ (Cash)', '$cashCount ការបញ្ជាទិញ', cashUsd),
            ('KHQR (បានបង់)', '$khqrCount ការបញ្ជាទិញ', khqrUsd),
            ('COD (រង់ចាំទទួល)', '$codCount ការបញ្ជាទិញ', codUsd),
          ].map(
            (b) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(b.$1, style: theme.textTheme.titleMedium),
                        Text(b.$2, style: theme.textTheme.bodySmall),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          CurrencyFormatter.formatUsd(b.$3),
                          style: AppTheme.tabular(
                            theme.textTheme.titleMedium,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          CurrencyFormatter.formatKhrFromUsd(b.$3),
                          style: AppTheme.tabular(theme.textTheme.labelSmall),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          AppInputField(
            label: 'កំណត់ចំណាំ (ស្រេចចិត្ត)',
            hintText: 'ឧ. ប្រាក់អាប់នៅសល់ក្នុងប្រអប់...',
            controller: _noteController,
            maxLines: 2,
          ),
          const SizedBox(height: 18),
          AppButton(
            label: 'បញ្ជាក់ការប្រគល់ប្រាក់',
            icon: Icons.check_circle_outline,
            onPressed: () => showConfirmHandoverModal(context),
          ),
        ],
      ),
    );
  }
}
