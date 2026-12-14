import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/services/firebase/auth_service.dart';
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
  bool _obscure = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _onContinue() async {
    final draft = RegistrationDraft(
      fullName: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      email: _emailController.text.trim().isEmpty ? null : _emailController.text.trim(),
      password: _passwordController.text,
    );

    if (!_authService.isFirebaseReady) {
      context.push(AppRoutes.registerStep2, extra: draft);
      return;
    }

    setState(() => _isLoading = true);
    try {
      final verificationId = await _authService.sendPhoneOtp(draft.phone);
      if (!mounted) return;
      context.push(
        AppRoutes.registerStep2,
        extra: draft.copyWith(verificationId: verificationId),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('មិនអាចផ្ញើកូដ OTP: $e')),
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
          onPressed: () => context.canPop() ? context.pop() : context.go(AppRoutes.welcome),
        ),
        title: const Text('បង្កើតគណនី'),
        actions: [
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
              const RegisterStepHeader(currentStep: 1),
              const SizedBox(height: 24),
              Text('គណនីម្ចាស់ហាង', style: theme.textTheme.headlineMedium),
              const SizedBox(height: 6),
              Text(
                'ចាប់ផ្តើមឥតគិតថ្លៃជាមួយ ៥០ មុខទំនិញ និង ១០០ ការបញ្ជាទិញ/ខែ។',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              AppInputField(
                label: 'ឈ្មោះពេញ',
                hintText: 'ឧ. សុខ ចាន់',
                controller: _nameController,
                prefixIcon: const Icon(Icons.person_outline),
              ),
              const SizedBox(height: 16),
              AppInputField(
                label: 'លេខទូរស័ព្ទ',
                hintText: '12 345 678',
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                prefixIcon: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                  child: Text(
                    '+855',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: AppColors.brandEmeraldDark,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              AppInputField(
                label: 'អ៊ីមែល (ស្រេចចិត្ត)',
                hintText: 'owner@storekh.com',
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
                  icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
              const SizedBox(height: 28),
              AppButton(
                label: 'បន្ត',
                icon: Icons.arrow_forward,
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
