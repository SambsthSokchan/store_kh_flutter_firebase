import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/services/firebase/auth_service.dart';
import '../../../core/widgets/widgets.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _authService = AuthService();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _otpController = TextEditingController();
  final _newPassController = TextEditingController();
  final _confirmPassController = TextEditingController();
  bool _useEmail = false;
  bool _otpSent = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _emailController.dispose();
    _otpController.dispose();
    _newPassController.dispose();
    _confirmPassController.dispose();
    super.dispose();
  }

  Future<void> _sendReset() async {
    setState(() => _isLoading = true);
    try {
      if (_useEmail) {
        if (_authService.isFirebaseReady) {
          await _authService.sendPasswordResetEmail(_emailController.text);
        }
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('បានផ្ញើតំណភ្ជាប់កំណត់ពាក្យសម្ងាត់ទៅអ៊ីមែល')),
          );
          context.go(AppRoutes.login);
        }
      } else {
        if (_authService.isFirebaseReady) {
          await _authService.sendPhoneOtp(_phoneController.text);
        }
        if (mounted) {
          setState(() => _otpSent = true);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('បានផ្ញើកូដ OTP 123456 តាម SMS')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('បរាជ័យ: $e')),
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
          onPressed: () => context.canPop() ? context.pop() : context.go(AppRoutes.login),
        ),
        title: const Text('កំណត់ពាក្យសម្ងាត់'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('ភ្លេចពាក្យសម្ងាត់មែនទេ?', style: theme.textTheme.headlineMedium),
              const SizedBox(height: 6),
              Text(
                'ស្នើសុំលេខកូដ SMS ៦ ខ្ទង់ ឬផ្ញើតំណភ្ជាប់តាមអ៊ីមែលដើម្បីកំណត់ពាក្យសម្ងាត់ថ្មី។',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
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
              const SizedBox(height: 18),
              if (_useEmail) ...[
                AppInputField(
                  label: 'អ៊ីមែលគណនី',
                  hintText: 'owner@storekh.com',
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: const Icon(Icons.email_outlined),
                ),
                const SizedBox(height: 24),
                AppButton(
                  label: 'ផ្ញើតំណភ្ជាប់កំណត់ពាក្យសម្ងាត់',
                  isLoading: _isLoading,
                  onPressed: _sendReset,
                ),
              ] else ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: AppInputField(
                        label: 'លេខទូរស័ព្ទ',
                        hintText: '+855 12 345 678',
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                      ),
                    ),
                    const SizedBox(width: 10),
                    AppButton(
                      label: _otpSent ? 'បានផ្ញើ' : 'ផ្ញើកូដ OTP',
                      isFullWidth: false,
                      variant: AppButtonVariant.secondary,
                      isLoading: _isLoading,
                      onPressed: _sendReset,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                AppInputField(
                  label: 'លេខកូដ OTP ៦ ខ្ទង់',
                  hintText: '123456',
                  controller: _otpController,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                AppInputField(
                  label: 'ពាក្យសម្ងាត់ថ្មី',
                  hintText: 'យ៉ាងតិច ៨ តួអក្សរ',
                  controller: _newPassController,
                  obscureText: true,
                ),
                const SizedBox(height: 16),
                AppInputField(
                  label: 'បញ្ជាក់ពាក្យសម្ងាត់ថ្មី',
                  hintText: 'បញ្ចូលពាក្យសម្ងាត់ម្តងទៀត',
                  controller: _confirmPassController,
                  obscureText: true,
                ),
                const SizedBox(height: 24),
                AppButton(
                  label: 'កំណត់ពាក្យសម្ងាត់ឡើងវិញ',
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('កំណត់ពាក្យសម្ងាត់ថ្មីជោគជ័យ')),
                    );
                    context.go(AppRoutes.login);
                  },
                ),
              ],
              const SizedBox(height: 12),
              AppButton(
                label: 'ត្រឡប់ទៅទំព័រចូលប្រើ',
                variant: AppButtonVariant.ghost,
                onPressed: () => context.go(AppRoutes.login),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
