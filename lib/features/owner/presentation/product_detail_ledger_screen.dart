import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/services/firebase/firestore_models.dart';
import '../../../core/services/firebase/session_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/widgets.dart';
import 'modals/stock_adjust_modal.dart';

class ProductDetailLedgerScreen extends StatefulWidget {
  const ProductDetailLedgerScreen({this.product, super.key});

  final ProductModel? product;

  @override
  State<ProductDetailLedgerScreen> createState() =>
      _ProductDetailLedgerScreenState();
}

class _ProductDetailLedgerScreenState extends State<ProductDetailLedgerScreen> {
  final _session = SessionService();
  String? _storeId;

  static const _fallbackProduct = ProductModel(
    id: 'SK-TS01',
    name: 'អាវយឺត Stock Kh កប្បាស',
    sku: 'SK-TS01',
    category: 'សម្លៀកបំពាក់',
    sellPriceUsd: 12.0,
    costPriceUsd: 6.5,
    stockQty: 24,
  );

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
    final initial = widget.product ?? _fallbackProduct;
    if (_storeId == null || !_session.isFirebaseReady) {
      return _buildScaffold(context, initial, const []);
    }

    final productRef = FirebaseFirestore.instance
        .collection('stores')
        .doc(_storeId)
        .collection('products')
        .doc(initial.id);

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: productRef.snapshots(),
      builder: (context, prodSnap) {
        final product = (prodSnap.hasData && prodSnap.data!.exists)
            ? ProductModel.fromDoc(prodSnap.data!)
            : initial;
        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: productRef
              .collection('stock_ledger')
              .orderBy('createdAt', descending: true)
              .snapshots(),
          builder: (context, ledgerSnap) {
            final ledgerDocs = ledgerSnap.data?.docs ?? const [];
            return _buildScaffold(context, product, ledgerDocs);
          },
        );
      },
    );
  }

  Widget _buildScaffold(
    BuildContext context,
    ProductModel product,
    List<QueryDocumentSnapshot<Map<String, dynamic>>> ledgerDocs,
  ) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('លម្អិតទំនិញ'),
        actions: [
          Center(
            child: AppBadge(
              label: product.sku,
              variant: AppBadgeVariant.neutral,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: () => context.push(AppRoutes.salesStaffShareProduct),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (product.imageUrl != null && product.imageUrl!.isNotEmpty) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      product.imageUrl!,
                      height: 160,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                Text(product.name, style: theme.textTheme.titleLarge),
                const SizedBox(height: 4),
                Text(
                  'SKU: ${product.sku} · ប្រភេទ: ${product.category}',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                AppBadge(
                  label: 'ស្តុកបច្ចុប្បន្ន: ${product.stockQty}',
                  variant: product.stockQty == 0
                      ? AppBadgeVariant.error
                      : product.stockQty <= product.lowStockThreshold
                          ? AppBadgeVariant.warning
                          : AppBadgeVariant.success,
                  showDot: true,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.brandEmeraldTint,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('តម្លៃលក់', style: theme.textTheme.labelSmall),
                            const SizedBox(height: 4),
                            Text(
                              CurrencyFormatter.formatUsd(product.sellPriceUsd),
                              style: AppTheme.tabular(
                                theme.textTheme.titleLarge,
                                color: AppColors.brandEmeraldDark,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              CurrencyFormatter.formatKhrFromUsd(
                                product.sellPriceUsd,
                              ),
                              style: AppTheme.tabular(theme.textTheme.bodySmall),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.lightSurfaceVariant,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  'តម្លៃដើម',
                                  style: theme.textTheme.labelSmall,
                                ),
                                const SizedBox(width: 4),
                                const Icon(Icons.lock_outline, size: 12),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              CurrencyFormatter.formatUsd(product.costPriceUsd),
                              style: AppTheme.tabular(
                                theme.textTheme.titleLarge,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              'សម្រាប់តែម្ចាស់ហាង (${CurrencyFormatter.formatKhrFromUsd(product.costPriceUsd)})',
                              style: AppTheme.tabular(theme.textTheme.labelSmall),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: '+ បញ្ចូលស្តុក',
                        onPressed: () => showStockAdjustModal(
                          context,
                          productId: product.id,
                          initialProduct: product.name,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: AppButton(
                        label: '- កែតម្រូវ / ខូចខាត',
                        variant: AppButtonVariant.outline,
                        onPressed: () => showStockAdjustModal(
                          context,
                          productId: product.id,
                          initialProduct: product.name,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text('ប្រវត្តិចលនាស្តុក', style: theme.textTheme.titleMedium),
          const SizedBox(height: 10),
          if (ledgerDocs.isEmpty)
            AppCard(
              child: Text(
                'មិនទាន់មានប្រវត្តិចលនាស្តុកនៅឡើយទេ។',
                style: theme.textTheme.bodySmall,
              ),
            )
          else
            ...ledgerDocs.map((doc) {
              final data = doc.data();
              final delta = (data['deltaQty'] as int?) ?? 0;
              final type = (data['movementType'] as String?) ?? 'in';
              final actor = (data['actorRole'] as String?) ?? 'owner';
              final note = (data['note'] as String?) ?? '';
              final title = switch (type) {
                'damaged' => 'ទំនិញខូច',
                'adjust' => 'កែសម្រួលស្តុក',
                _ => 'បញ្ចូលស្តុកថ្មី',
              };
              final deltaText = delta >= 0 ? '+$delta' : '$delta';
              final deltaColor = delta >= 0
                  ? AppColors.brandEmeraldDark
                  : AppColors.statusUnpaid;

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AppCard(
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(title, style: theme.textTheme.titleMedium),
                            const SizedBox(height: 2),
                            Text(
                              'ដោយ: $actor${note.isNotEmpty ? ' · $note' : ''}',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Text(
                        deltaText,
                        style: AppTheme.tabular(
                          theme.textTheme.titleLarge,
                          color: deltaColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
