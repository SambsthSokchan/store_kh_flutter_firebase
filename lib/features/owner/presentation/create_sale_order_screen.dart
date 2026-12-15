import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/services/firebase/firestore_models.dart';
import '../../../core/services/firebase/firestore_repositories.dart';
import '../../../core/services/firebase/session_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/widgets.dart';
import '../../sales_staff/presentation/modals/quick_add_customer_modal.dart';

class CreateSaleOrderScreen extends StatefulWidget {
  const CreateSaleOrderScreen({super.key});

  @override
  State<CreateSaleOrderScreen> createState() => _CreateSaleOrderScreenState();
}

class _CreateSaleOrderScreenState extends State<CreateSaleOrderScreen> {
  final _session = SessionService();
  final _productRepo = ProductRepository();
  final Map<String, int> _quantities = {};

  String? _storeId;
  String _paymentMethod = 'KHQR';
  bool _isPaid = true;
  bool _isSaving = false;
  final _phoneController = TextEditingController();
  final _deliveryController = TextEditingController(text: '0.00');

  static const _demoProducts = [
    ProductModel(
      id: 'SK-TS01',
      name: 'អាវយឺត Stock Kh',
      sku: 'SK-TS01',
      category: 'សម្លៀកបំពាក់',
      sellPriceUsd: 12.00,
      costPriceUsd: 6.50,
      stockQty: 24,
    ),
    ProductModel(
      id: 'SKU-027',
      name: 'កាហ្វេឡាតេទឹកកក',
      sku: 'SKU-027',
      category: 'ភេសជ្ជៈ',
      sellPriceUsd: 4.50,
      costPriceUsd: 2.20,
      stockQty: 3,
    ),
  ];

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
  void dispose() {
    _phoneController.dispose();
    _deliveryController.dispose();
    super.dispose();
  }

  double _computeTotal(List<ProductModel> products) {
    final delivery = double.tryParse(_deliveryController.text) ?? 0;
    var itemsTotal = 0.0;
    for (final p in products) {
      itemsTotal += (_quantities[p.id] ?? 0) * p.sellPriceUsd;
    }
    return itemsTotal + delivery;
  }

  Future<void> _submitOrder(List<ProductModel> products) async {
    final selectedItems = products
        .where((p) => (_quantities[p.id] ?? 0) > 0)
        .map(
          (p) => OrderItem(
            productId: p.id,
            name: p.name,
            qty: _quantities[p.id]!,
            unitPriceUsd: p.sellPriceUsd,
          ),
        )
        .toList();

    if (selectedItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('សូមជ្រើសរើសទំនិញយ៉ាងតិច ១ មុខ')),
      );
      return;
    }

    final total = _computeTotal(products);
    if (_storeId != null && _session.isFirebaseReady) {
      setState(() => _isSaving = true);
      try {
        final nowId = 'INV-${DateTime.now().millisecondsSinceEpoch % 10000}';
        await OrderRepository().createOrder(
          _storeId!,
          OrderModel(
            id: nowId,
            invoiceNumber: '#$nowId',
            customerName: _phoneController.text.trim().isEmpty
                ? 'អតិថិជន'
                : _phoneController.text.trim(),
            customerPhone: _phoneController.text.trim(),
            items: selectedItems,
            totalUsd: total,
            paymentMethod: _paymentMethod,
            status: _isPaid ? 'paid' : 'unpaid',
            packingStatus: 'pending',
          ),
        );
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('បរាជ័យ: $e')),
          );
          setState(() => _isSaving = false);
        }
        return;
      }
      if (mounted) setState(() => _isSaving = false);
    }

    if (!mounted) return;
    context.push(AppRoutes.ownerDigitalReceipt);
  }

  @override
  Widget build(BuildContext context) {
    if (_storeId == null || !_session.isFirebaseReady) {
      return _buildScaffold(context, _demoProducts);
    }

    return StreamBuilder<List<ProductModel>>(
      stream: _productRepo.watchProducts(_storeId!),
      builder: (context, snapshot) {
        final products = snapshot.data ?? const <ProductModel>[];
        return _buildScaffold(context, products);
      },
    );
  }

  Widget _buildScaffold(BuildContext context, List<ProductModel> products) {
    final theme = Theme.of(context);
    final selectedCount =
        products.where((p) => (_quantities[p.id] ?? 0) > 0).length;
    final totalUsd = _computeTotal(products);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('បង្កើតការលក់ថ្មី'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text('\$1 = 4,100 ៛', style: theme.textTheme.labelSmall),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            border: Border(top: BorderSide(color: theme.colorScheme.outline)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('សរុប:', style: theme.textTheme.titleMedium),
                  Text(
                    '${CurrencyFormatter.formatUsd(totalUsd)} / ${CurrencyFormatter.formatKhrFromUsd(totalUsd)}',
                    style: AppTheme.tabular(
                      theme.textTheme.titleMedium,
                      color: AppColors.brandEmeraldDark,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              AppButton(
                label: 'បញ្ជាក់ និងចេញវិក្កយបត្រ',
                icon: Icons.receipt_long,
                isLoading: _isSaving,
                onPressed: () => _submitOrder(products),
              ),
            ],
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('ជ្រើសរើសទំនិញ', style: theme.textTheme.titleMedium),
              Row(
                children: [
                  AppBadge(
                    label: '$selectedCount មុខបានជ្រើស',
                    variant: AppBadgeVariant.success,
                  ),
                  TextButton(
                    onPressed: () => context.push(AppRoutes.ownerAddEditProduct),
                    child: const Text('+ បន្ថែមទំនិញ'),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (products.isEmpty)
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'មិនទាន់មានទំនិញក្នុងស្តុកទេ។',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 8),
                  AppButton(
                    label: '+ បន្ថែមទំនិញថ្មី',
                    variant: AppButtonVariant.secondary,
                    onPressed: () => context.push(AppRoutes.ownerAddEditProduct),
                  ),
                ],
              ),
            )
          else
            ...products.map((p) {
              final qty = _quantities[p.id] ?? 0;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _QtyProductTile(
                  name: p.name,
                  price: p.sellPriceUsd,
                  stockLabel: 'ស្តុក: ${p.stockQty}',
                  qty: qty,
                  onDecrement: () => setState(() {
                    _quantities[p.id] = qty > 0 ? qty - 1 : 0;
                  }),
                  onIncrement: () => setState(() {
                    _quantities[p.id] = qty + 1;
                  }),
                ),
              );
            }),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: AppInputField(
                  label: 'លេខទូរស័ព្ទអតិថិជន',
                  hintText: '012 778 990',
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                ),
              ),
              const SizedBox(width: 10),
              AppButton(
                label: '+ បន្ថែមអតិថិជន',
                variant: AppButtonVariant.secondary,
                isFullWidth: false,
                onPressed: () => showQuickAddCustomerModal(context),
              ),
            ],
          ),
          const SizedBox(height: 14),
          AppInputField(
            label: 'ថ្លៃដឹកជញ្ជូន (\$)',
            controller: _deliveryController,
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          Text('វិធីសាស្ត្រទូទាត់', style: theme.textTheme.labelLarge),
          const SizedBox(height: 8),
          Row(
            children: ['សាច់ប្រាក់', 'KHQR', 'COD'].map((m) {
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Center(child: Text(m)),
                    selected: _paymentMethod == m,
                    onSelected: (_) => setState(() => _paymentMethod = m),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Text('ស្ថានភាពទូទាត់', style: theme.textTheme.labelLarge),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: const Center(child: Text('បានបង់ប្រាក់')),
                  selected: _isPaid,
                  onSelected: (_) => setState(() => _isPaid = true),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ChoiceChip(
                  label: const Center(child: Text('មិនទាន់បង់ប្រាក់')),
                  selected: !_isPaid,
                  onSelected: (_) => setState(() => _isPaid = false),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text('បង្កាន់ដៃផ្ទេរប្រាក់', style: theme.textTheme.labelLarge),
          const SizedBox(height: 8),
          AppCard(
            backgroundColor: AppColors.lightSurfaceVariant,
            child: Row(
              children: [
                const Icon(Icons.receipt, color: AppColors.warehouseBlue),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('ABA_KHQR_Slip.jpg', style: theme.textTheme.labelLarge),
                      Text('បានភ្ជាប់ · ២៤០ KB', style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
                const Icon(Icons.check_circle, color: AppColors.brandEmerald),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QtyProductTile extends StatelessWidget {
  const _QtyProductTile({
    required this.name,
    required this.price,
    required this.stockLabel,
    required this.qty,
    required this.onDecrement,
    required this.onIncrement,
  });

  final String name;
  final double price;
  final String stockLabel;
  final int qty;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: theme.textTheme.titleMedium),
                Text(
                  '${CurrencyFormatter.formatUsd(price)} · $stockLabel',
                  style: AppTheme.tabular(theme.textTheme.bodySmall),
                ),
              ],
            ),
          ),
          Row(
            children: [
              IconButton.outlined(
                icon: const Icon(Icons.remove, size: 18),
                onPressed: onDecrement,
              ),
              SizedBox(
                width: 32,
                child: Text(
                  '$qty',
                  textAlign: TextAlign.center,
                  style: AppTheme.tabular(theme.textTheme.titleMedium),
                ),
              ),
              IconButton.filled(
                icon: const Icon(Icons.add, size: 18),
                onPressed: onIncrement,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
