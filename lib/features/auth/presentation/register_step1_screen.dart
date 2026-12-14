import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/services/firebase/auth_service.dart';
import '../../../core/services/firebase/firestore_models.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';
import 'widgets/register_step_header.dart';
import 'widgets/registration_draft.dart';

class RegisterStep1Screen extends StatefulWidget {
  const RegisterStep1Screen({super.key});

  @override
  State<RegisterStep1Screen> createState() => _RegisterStep1ScreenState();
}

class _RegisterStep1ScreenState extends State<RegisterStep1Screen> {
  final _authService = AuthService();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _storeCodeController = TextEditingController();

  UserRole _selectedRole = UserRole.owner;
  bool _useEmail = false;
  bool _obscure = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _storeCodeController.dispose();
    super.dispose();
  }

  Future<void> _onContinue() async {
    final draft = RegistrationDraft(
      fullName: _nameController.text.trim(),
      phone: _useEmail ? '' : _phoneController.text.trim(),
      email: _useEmail && _emailController.text.trim().isNotEmpty
          ? _emailController.text.trim()
          : null,
      password: _passwordController.text,
      role: _selectedRole,
      storeCode: _selectedRole == UserRole.owner
          ? null
          : (_storeCodeController.text.trim().isEmpty
              ? 'ST-104'
              : _storeCodeController.text.trim()),
    );

    if (!_authService.isFirebaseReady) {
      if (_useEmail) {
        if (draft.isOwner) {
          context.push(AppRoutes.registerStep3, extra: draft);
        } else {
          context.go(_authService.routeForRole(draft.role));
        }
      } else {
        context.push(AppRoutes.registerStep2, extra: draft);
      }
      return;
    }

    setState(() => _isLoading = true);
    try {
      if (_useEmail) {
        final cred = await _authService.signUpWithEmail(
          email: draft.email ?? '',
          password: draft.password,
        );
        if (!mounted) return;
        if (draft.isOwner) {
          context.push(AppRoutes.registerStep3, extra: draft);
        } else {
          if (cred.user != null) {
            await _authService.createStaffProfile(
              uid: cred.user!.uid,
              name: draft.fullName,
              phone: draft.phone,
              email: draft.email,
              role: draft.role,
              storeId: draft.storeCode ?? 'ST-104',
            );
          }
          if (!mounted) return;
          context.go(_authService.routeForRole(draft.role));
        }
      } else {
        final verificationId = await _authService.sendPhoneOtp(draft.phone);
        if (!mounted) return;
        context.push(
          AppRoutes.registerStep2,
          extra: draft.copyWith(verificationId: verificationId),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('ការចុះឈ្មោះបរាជ័យ: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isOwner = _selectedRole == UserRole.owner;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go(AppRoutes.welcome),
        ),
        title: const Text('បង្កើតគណនី'),
        actions: [
          if (isOwner)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Text(
                  '១ / ៣',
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
              if (isOwner) ...[
                const RegisterStepHeader(currentStep: 1),
                const SizedBox(height: 20),
              ],
              Text(
                isOwner ? 'គណនីម្ចាស់ហាង' : 'គណនីបុគ្គលិក',
                style: theme.textTheme.headlineMedium,
              ),
              const SizedBox(height: 6),
              Text(
                isOwner
                    ? 'ចាប់ផ្តើមឥតគិតថ្លៃជាមួយ ៥០ មុខទំនិញ និង ១០០ ការបញ្ជាទិញ/ខែ។'
                    : 'ចូលរួមជាមួយហាងដែលមានស្រាប់ដោយប្រើលេខកូដហាង (មិនបាច់ដំឡើងហាងថ្មីទេ)។',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              Text('ប្រភេទគណនី', style: theme.textTheme.labelLarge),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('ម្ចាស់ហាង'),
                    selected: _selectedRole == UserRole.owner,
                    onSelected: (_) =>
                        setState(() => _selectedRole = UserRole.owner),
                  ),
                  ChoiceChip(
                    label: const Text('បុគ្គលិកលក់'),
                    selected: _selectedRole == UserRole.salesStaff,
                    onSelected: (_) =>
                        setState(() => _selectedRole = UserRole.salesStaff),
                  ),
                  ChoiceChip(
                    label: const Text('អ្នកគ្រប់គ្រងស្តុក'),
                    selected: _selectedRole == UserRole.stockKeeper,
                    onSelected: (_) =>
                        setState(() => _selectedRole = UserRole.stockKeeper),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              AppInputField(
                label: 'ឈ្មោះពេញ',
                hintText: 'ឧ. សុខ ចាន់',
                controller: _nameController,
                prefixIcon: const Icon(Icons.person_outline),
              ),
              if (!isOwner) ...[
                const SizedBox(height: 16),
                AppInputField(
                  label: 'លេខកូដហាង (Store Code)',
                  hintText: 'ឧ. ST-104',
                  controller: _storeCodeController,
                  prefixIcon: const Icon(Icons.storefront_outlined),
                ),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text('ទូរស័ព្ទ (+855)')),
                      selected: !_useEmail,
                      onSelected: (_) => setState(() => _useEmail = false),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text('អ៊ីមែល (Email)')),
                      selected: _useEmail,
                      onSelected: (_) => setState(() => _useEmail = true),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (!_useEmail)
                AppInputField(
                  label: 'លេខទូរស័ព្ទ',
                  hintText: '12 345 678',
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  prefixIcon: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                    child: Text(
                      '+855',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: AppColors.brandEmeraldDark,
                      ),
                    ),
                  ),
                )
              else
                AppInputField(
                  label: 'អ៊ីមែល',
                  hintText: 'staff@storekh.com',
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: const Icon(Icons.email_outlined),
                ),
              const SizedBox(height: 16),
              AppInputField(
                label: 'ពាក្យសម្ងាត់',
                hintText: 'យ៉ាងតិច ៨ តួអក្សរ',
                helperText: 'យ៉ាងតិច ៨ តួអក្សរ',
                controller: _passwordController,
                obscureText: _obscure,
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscure
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
              const SizedBox(height: 28),
              AppButton(
                label: isOwner ? 'បន្ត' : 'បង្កើតគណនីបុគ្គលិក',
                icon: isOwner ? Icons.arrow_forward : Icons.check_circle_outline,
                isLoading: _isLoading,
                onPressed: _onContinue,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
