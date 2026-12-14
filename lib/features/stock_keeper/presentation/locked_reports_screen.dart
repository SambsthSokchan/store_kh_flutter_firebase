import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';

/// Locked Reports tab for Stock Keeper per ROLE_PERMISSIONS_MATRIX.md.
class LockedReportsScreen extends StatelessWidget {
  const LockedReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('របាយការណ៍')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: AppCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppColors.warehouseBlueTint,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.lock_outline,
                    size: 32,
                    color: AppColors.warehouseBlue,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'របាយការណ៍ហិរញ្ញវត្ថុត្រូវបានចាក់សោ',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  'តួនាទី "អ្នកគ្រប់គ្រងស្តុក" មិនអាចមើលតម្លៃលក់ ថ្លៃដើម ឬរបាយការណ៍ប្រាក់ចំណេញបានទេ។ មានតែម្ចាស់ហាងប៉ុណ្ណោះដែលអាចចូលមើលបាន។',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
