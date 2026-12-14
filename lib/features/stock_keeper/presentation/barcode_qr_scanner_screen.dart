import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../owner/presentation/modals/stock_adjust_modal.dart';

class BarcodeQrScannerScreen extends StatefulWidget {
  const BarcodeQrScannerScreen({super.key});

  @override
  State<BarcodeQrScannerScreen> createState() => _BarcodeQrScannerScreenState();
}

class _BarcodeQrScannerScreenState extends State<BarcodeQrScannerScreen> {
  bool _flashOn = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Theme(
      data: AppTheme.warehouseBlue(),
      child: Scaffold(
        backgroundColor: AppColors.darkBackground,
        appBar: AppBar(
          backgroundColor: AppColors.darkBackground,
          foregroundColor: Colors.white,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.pop(),
          ),
          title: const Text('ស្កេនបាកូដ / QR'),
          actions: [
            IconButton(
              icon: Icon(_flashOn ? Icons.flash_on : Icons.flash_off),
              onPressed: () => setState(() => _flashOn = !_flashOn),
            ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 220,
                      height: 220,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.warehouseBlue,
                          width: 3,
                        ),
                      ),
                      child: const Icon(
                        Icons.qr_code_2,
                        size: 140,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'ដាក់បាកូដ ឬ QR ទំនិញក្នុងប្រអប់ដើម្បីស្កេន',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'អាវយឺត Stock Kh',
                              style: theme.textTheme.titleMedium,
                            ),
                            Text('SK-TS01', style: theme.textTheme.labelSmall),
                          ],
                        ),
                        const AppBadge(
                          label: 'ស្តុកបច្ចុប្បន្ន: 24',
                          variant: AppBadgeVariant.info,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'តម្លៃ: *** (លាក់សម្រាប់អ្នកគ្រប់គ្រងស្តុក)',
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: AppButton(
                            label: '+ បញ្ចូលស្តុក',
                            onPressed: () => showStockAdjustModal(context),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: AppButton(
                            label: '- កែតម្រូវ',
                            variant: AppButtonVariant.outline,
                            onPressed: () => showStockAdjustModal(context),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
