import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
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
  int _tshirtQty = 2;
  int _coffeeQty = 0;
  String _paymentMethod = 'KHQR';
  bool _isPaid = true;
  final _phoneController = TextEditingController(text: '012 778 990');
  final _deliveryController = TextEditingController(text: '1.50');

  @override
  void dispose() {
    _phoneController.dispose();
    _deliveryController.dispose();
    super.dispose();
  }

  double get _totalUsd {
    final delivery = double.tryParse(_deliveryController.text) ?? 0;
    return (_tshirtQty * 12.0) + (_coffeeQty * 4.5) + delivery;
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
                    '${CurrencyFormatter.formatUsd(_totalUsd)} / ${CurrencyFormatter.formatKhrFromUsd(_totalUsd)}',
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
                onPressed: () => context.push(AppRoutes.ownerDigitalReceipt),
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
              AppBadge(
                label:
                    '${(_tshirtQty > 0 ? 1 : 0) + (_coffeeQty > 0 ? 1 : 0)} មុខបានជ្រើស',
                variant: AppBadgeVariant.success,
              ),
            ],
          ),
          const SizedBox(height: 10),
          _QtyProductTile(
            name: 'អាវយឺត Stock Kh',
            price: 12.00,
            stockLabel: 'ស្តុក: 24',
            qty: _tshirtQty,
            onDecrement: () => setState(
              () => _tshirtQty = _tshirtQty > 0 ? _tshirtQty - 1 : 0,
            ),
            onIncrement: () => setState(() => _tshirtQty++),
          ),
          const SizedBox(height: 10),
          _QtyProductTile(
            name: 'កាហ្វេឡាតេទឹកកក',
            price: 4.50,
            stockLabel: 'ស្តុកតិច: 3',
            qty: _coffeeQty,
            onDecrement: () => setState(
              () => _coffeeQty = _coffeeQty > 0 ? _coffeeQty - 1 : 0,
            ),
            onIncrement: () => setState(() => _coffeeQty++),
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: AppInputField(
                  label: 'លេខទូរស័ព្ទអតិថិជន',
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
                      Text(
                        'ABA_KHQR_Slip.jpg',
                        style: theme.textTheme.labelLarge,
                      ),
                      Text(
                        'បានភ្ជាប់ · ២៤០ KB',
                        style: theme.textTheme.bodySmall,
                      ),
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
