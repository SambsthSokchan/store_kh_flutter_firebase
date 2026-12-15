import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/services/firebase/auth_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _authService = AuthService();
  final _emailController = TextEditingController();
  bool _isLoading = false;
  String? _sentToEmail;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _sendReset() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final email = _emailController.text.trim();
    setState(() => _isLoading = true);
    try {
      if (_authService.isFirebaseReady) {
        await _authService.sendPasswordResetEmail(email);
      }
      if (mounted) {
        setState(() => _sentToEmail = email);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('បានផ្ញើតំណភ្ជាប់កំណត់ពាក្យសម្ងាត់ទៅ $email'),
          ),
        );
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
          onPressed: () =>
              context.canPop() ? context.pop() : context.go(AppRoutes.login),
        ),
        title: const Text('កំណត់ពាក្យសម្ងាត់'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('ភ្លេចពាក្យសម្ងាត់មែនទេ?', style: theme.textTheme.headlineMedium),
                const SizedBox(height: 6),
                Text(
                  'បញ្ចូលអ៊ីមែលរបស់អ្នក ដើម្បីទទួលតំណភ្ជាប់កំណត់ពាក្យសម្ងាត់ថ្មី។',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
                AppInputField(
                  label: 'អ៊ីមែលគណនី',
                  hintText: 'owner@storekh.com',
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) => (v == null || !v.contains('@'))
                      ? 'សូមបញ្ចូលអ៊ីមែលត្រឹមត្រូវ'
                      : null,
                  prefixIcon: const Icon(Icons.email_outlined),
                ),
                const SizedBox(height: 24),
                if (_sentToEmail != null) ...[
                  AppCard(
                    backgroundColor: AppColors.brandEmeraldTint,
                    borderColor: AppColors.brandEmerald.withValues(alpha: 0.35),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.mark_email_read_outlined,
                          color: AppColors.brandEmeraldDark,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'បានផ្ញើតំណភ្ជាប់កំណត់ពាក្យសម្ងាត់រួចរាល់',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  color: AppColors.brandEmeraldDark,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'សូមពិនិត្យប្រអប់សារ (Inbox) ឬ Spam/Junk របស់អ៊ីមែល $_sentToEmail។',
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                AppButton(
                  label: _sentToEmail == null
                      ? 'ផ្ញើតំណភ្ជាប់កំណត់ពាក្យសម្ងាត់'
                      : 'ផ្ញើម្តងទៀត',
                  icon: Icons.email_outlined,
                  isLoading: _isLoading,
                  onPressed: _sendReset,
                ),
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
      ),
    );
  }
}
