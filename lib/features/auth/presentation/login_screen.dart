import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/services/firebase/auth_service.dart';
import '../../../core/services/firebase/firestore_models.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _authService = AuthService();
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _useEmail = false;
  bool _otpSent = false;
  bool _obscurePassword = true;
  bool _isLoading = false;
  String? _verificationId;

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (!_authService.isFirebaseReady) {
      context.go(_authService.routeForRole(UserRole.owner));
      return;
    }

    setState(() => _isLoading = true);
    try {
      String? uid;
      if (_useEmail) {
        final cred = await _authService.signInWithEmail(
          email: _emailController.text,
          password: _passwordController.text,
        );
        uid = cred.user?.uid;
      } else {
        if (!_otpSent) {
          final id = await _authService.sendPhoneOtp(_phoneController.text);
          if (mounted) {
            setState(() {
              _verificationId = id;
              _otpSent = true;
              _isLoading = false;
            });
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('បានផ្ញើកូដ OTP តាម SMS')),
            );
          }
          return;
        }
        final cred = await _authService.verifyOtp(
          verificationId: _verificationId ?? '',
          smsCode: _otpController.text,
        );
        uid = cred.user?.uid;
      }

      if (!mounted) return;
      if (uid != null) {
        final profile = await _authService.fetchUserProfile(uid);
        if (!mounted) return;
        final role = profile?.role ?? UserRole.owner;
        context.go(_authService.routeForRole(role));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('ការចូលគណនីបរាជ័យ: $e')),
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
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRoutes.welcome);
            }
          },
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(9999),
                  border: Border.all(color: theme.colorScheme.outline),
                ),
                child: Text('ខ្មែរ / EN', style: theme.textTheme.labelMedium),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),
                Text('សូមស្វាគមន៍', style: theme.textTheme.headlineLarge),
                const SizedBox(height: 6),
                Text(
                  'សូមចូលគណនីដើម្បីគ្រប់គ្រងស្តុក និងការលក់ហាងរបស់អ្នក។',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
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
                const SizedBox(height: 18),
                if (!_useEmail) ...[
                  AppInputField(
                    label: 'លេខទូរស័ព្ទ',
                    hintText: '12 345 678',
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'សូមបញ្ចូលលេខទូរស័ព្ទ'
                        : null,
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
                  ),
                  if (_otpSent) ...[
                    const SizedBox(height: 16),
                    AppInputField(
                      label: 'លេខកូដ OTP ៦ ខ្ទង់',
                      hintText: '123456',
                      controller: _otpController,
                      keyboardType: TextInputType.number,
                      validator: (v) => (v == null || v.trim().length < 6)
                          ? 'សូមបញ្ចូលលេខកូដ OTP ៦ ខ្ទង់'
                          : null,
                      prefixIcon: const Icon(Icons.sms_outlined),
                    ),
                  ],
                ] else ...[
                  AppInputField(
                    label: 'អ៊ីមែល',
                    hintText: 'owner@storekh.com',
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    validator: (v) => (v == null || !v.contains('@'))
                        ? 'សូមបញ្ចូលអ៊ីមែលត្រឹមត្រូវ'
                        : null,
                    prefixIcon: const Icon(Icons.email_outlined),
                  ),
                  const SizedBox(height: 16),
                  AppInputField(
                    label: 'ពាក្យសម្ងាត់',
                    hintText: 'បញ្ចូលពាក្យសម្ងាត់',
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    validator: (v) => (v == null || v.isEmpty)
                        ? 'សូមបញ្ចូលពាក្យសម្ងាត់'
                        : null,
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                      onPressed: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                    ),
                  ),
                ],
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => context.push(AppRoutes.forgotPassword),
                    child: const Text('ភ្លេចពាក្យសម្ងាត់?'),
                  ),
                ),
                const SizedBox(height: 16),
                AppButton(
                  label: (!_useEmail && !_otpSent && _authService.isFirebaseReady)
                      ? 'ផ្ញើកូដ OTP'
                      : 'ចូលគណនី',
                  icon: Icons.login,
                  isLoading: _isLoading,
                  onPressed: _handleLogin,
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'មិនទាន់មានគណនីបុគ្គលិក? ',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    GestureDetector(
                      onTap: () =>
                          context.push('${AppRoutes.registerStep1}?mode=staff'),
                      child: Text(
                        'ចុះឈ្មោះថ្មី',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: AppColors.brandEmeraldDark,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
