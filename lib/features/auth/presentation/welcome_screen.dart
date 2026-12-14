import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  bool _isKhmer = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  InkWell(
                    onTap: () => setState(() => _isKhmer = !_isKhmer),
                    borderRadius: BorderRadius.circular(9999),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(9999),
                        border: Border.all(color: theme.colorScheme.outline),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.translate,
                            size: 16,
                            color: AppColors.brandEmeraldDark,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _isKhmer ? 'ខ្មែរ / EN' : 'EN / ខ្មែរ',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Center(
                child: Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        AppColors.brandEmeraldDark,
                        AppColors.brandEmerald,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    'S',
                    style: TextStyle(
                      fontSize: 38,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Stock Kh',
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineLarge?.copyWith(
                  color: AppColors.brandEmeraldDark,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _isKhmer
                    ? 'គ្រប់គ្រងស្តុក និងការលក់សម្រាប់អាជីវកម្ម'
                    : 'Inventory & Sales Management for Cambodian SMEs',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                _isKhmer
                    ? 'តាមដានស្តុកទំនិញ និងការបញ្ជាទិញយ៉ាងងាយស្រួល ជាមួយប្រាក់ដុល្លារ (\$) និងប្រាក់រៀល (៛)'
                    : 'Track inventory and orders effortlessly in USD (\$) and Khmer Riel (៛).',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.brandEmeraldTint,
                    borderRadius: BorderRadius.circular(9999),
                    border: Border.all(
                      color: AppColors.brandEmerald.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.currency_exchange,
                        size: 16,
                        color: AppColors.brandEmeraldDark,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '\$1 = 4,100 ៛ · ប្រាក់ដុល្លារ និងរៀល',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: AppColors.brandEmeraldDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              AppButton(
                label: 'ចូលគណនី',
                icon: Icons.login,
                onPressed: () => context.push(AppRoutes.login),
              ),
              const SizedBox(height: 12),
              AppButton(
                label: 'ចុះឈ្មោះហាងថ្មី',
                variant: AppButtonVariant.outline,
                icon: Icons.storefront_outlined,
                onPressed: () => context.push(AppRoutes.registerStep1),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
