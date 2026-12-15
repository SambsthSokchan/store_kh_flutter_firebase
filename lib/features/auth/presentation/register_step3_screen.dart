import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/services/firebase/auth_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';
import 'widgets/register_step_header.dart';
import 'widgets/registration_draft.dart';

class RegisterStep3Screen extends StatefulWidget {
  const RegisterStep3Screen({this.draft, super.key});

  final RegistrationDraft? draft;

  @override
  State<RegisterStep3Screen> createState() => _RegisterStep3ScreenState();
}

class _RegisterStep3ScreenState extends State<RegisterStep3Screen> {
  final _authService = AuthService();
  final _storeNameController = TextEditingController();
  final _storeCodeController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  String _selectedType = 'សម្លៀកបំពាក់';
  bool _isLoading = false;

  static const _businessTypes = [
    'សម្លៀកបំពាក់',
    'គ្រឿងអេឡិចត្រូនិក',
    'គ្រឿងសម្អាង',
    'លក់រាយ និងមីនីម៉ាត',
  ];

  @override
  void dispose() {
    _storeNameController.dispose();
    _storeCodeController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _finishSetup() async {
    final user = _authService.currentUser;
    if (!_authService.isFirebaseReady || user == null) {
      context.go(AppRoutes.ownerDashboard);
      return;
    }

    setState(() => _isLoading = true);
    try {
      await _authService.createOwnerAndStore(
        uid: user.uid,
        ownerName: widget.draft?.fullName ?? 'ម្ចាស់ហាង',
        ownerPhone: widget.draft?.phone ?? _phoneController.text,
        ownerEmail: widget.draft?.email,
        storeName: _storeNameController.text.isEmpty
            ? 'ហាងថ្មី Stock Kh'
            : _storeNameController.text,
        businessType: _selectedType,
        storePhone: _phoneController.text,
        address: _addressController.text,
        storeCode: _storeCodeController.text,
      );
      if (!mounted) return;
      context.go(AppRoutes.ownerDashboard);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('មិនអាចរក្សាទុកព័ត៌មានហាង: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.canPop() ? context.pop() : context.go(AppRoutes.registerStep2),
        ),
        title: const Text('ដំឡើងព័ត៌មានហាង'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '៣ / ៣',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: AppColors.brandEmeraldDark,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const RegisterStepHeader(currentStep: 3),
              const SizedBox(height: 24),
              AppInputField(
                label: 'ឈ្មោះហាង',
                hintText: 'ឧ. ហាង សុខា ម៉ាត',
                controller: _storeNameController,
                prefixIcon: const Icon(Icons.storefront_outlined),
              ),
              const SizedBox(height: 16),
              AppInputField(
                label: 'លេខកូដហាង (Store Code សម្រាប់បុគ្គលិក)',
                hintText: 'ឧ. SBSC01 (ទុកទទេដើម្បីបង្កើតស្វ័យប្រវត្តិ)',
                controller: _storeCodeController,
                prefixIcon: const Icon(Icons.qr_code_outlined),
              ),
              const SizedBox(height: 16),
              Text('ប្រភេទអាជីវកម្ម', style: theme.textTheme.labelLarge),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _businessTypes.map((type) {
                  return ChoiceChip(
                    label: Text(type),
                    selected: _selectedType == type,
                    onSelected: (_) => setState(() => _selectedType = type),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              AppCard(
                backgroundColor: AppColors.brandEmeraldTint,
                borderColor: AppColors.brandEmerald.withValues(alpha: 0.3),
                child: Row(
                  children: [
                    const Icon(Icons.currency_exchange, color: AppColors.brandEmeraldDark),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('អត្រាប្តូរប្រាក់លំនាំដើម', style: theme.textTheme.labelLarge),
                          Text(
                            '\$1 = 4,100 ៛',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppColors.brandEmeraldDark,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              AppInputField(
                label: 'លេខទូរស័ព្ទហាង',
                hintText: '+855 12 345 678',
                controller: _phoneController,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 16),
              AppInputField(
                label: 'អាសយដ្ឋាន',
                hintText: 'ផ្លូវ ២៧១, សង្កាត់ទឹកល្អក់, ភ្នំពេញ',
                controller: _addressController,
                maxLines: 2,
              ),
              const SizedBox(height: 24),
              AppButton(
                label: 'បញ្ចប់ការដំឡើង',
                icon: Icons.check_circle_outline,
                isLoading: _isLoading,
                onPressed: _finishSetup,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
