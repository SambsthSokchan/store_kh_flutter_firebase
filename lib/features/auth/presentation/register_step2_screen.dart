import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/services/firebase/auth_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';
import 'widgets/register_step_header.dart';
import 'widgets/registration_draft.dart';

class RegisterStep2Screen extends StatefulWidget {
  const RegisterStep2Screen({this.draft, super.key});

  final RegistrationDraft? draft;

  @override
  State<RegisterStep2Screen> createState() => _RegisterStep2ScreenState();
}

class _RegisterStep2ScreenState extends State<RegisterStep2Screen> {
  final _authService = AuthService();
  final List<TextEditingController> _controllers =
      List.generate(6, (_) => TextEditingController());
  bool _isLoading = false;

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _verifyAndContinue() async {
    final code = _controllers.map((c) => c.text.trim()).join();
    final draft = widget.draft;

    if (!_authService.isFirebaseReady || draft?.verificationId == null) {
      if (draft == null || draft.isOwner) {
        context.push(AppRoutes.registerStep3, extra: draft);
      } else {
        context.go(_authService.routeForRole(draft.role));
      }
      return;
    }

    setState(() => _isLoading = true);
    try {
      final cred = await _authService.verifyOtp(
        verificationId: draft!.verificationId!,
        smsCode: code.isEmpty ? '123456' : code,
      );
      if (draft.email != null && draft.password.isNotEmpty) {
        await _authService.linkEmailCredential(
          email: draft.email!,
          password: draft.password,
        );
      }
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
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('ការផ្ទៀងផ្ទាត់ OTP បរាជ័យ: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final phoneDisplay = widget.draft?.phone.isNotEmpty == true
        ? _authService.normalizeKhPhone(widget.draft!.phone)
        : '+855 12 *** 678';

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.canPop() ? context.pop() : context.go(AppRoutes.registerStep1),
        ),
        title: const Text('ផ្ទៀងផ្ទាត់លេខទូរស័ព្ទ'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '២ / ៣',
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
              const RegisterStepHeader(currentStep: 2),
              const SizedBox(height: 24),
              Text('បញ្ចូលលេខកូដ ៦ ខ្ទង់', style: theme.textTheme.headlineMedium),
              const SizedBox(height: 6),
              Text(
                'បានផ្ញើតាម SMS ទៅកាន់ $phoneDisplay ។',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(6, (i) {
                  return SizedBox(
                    width: 48,
                    child: TextField(
                      controller: _controllers[i],
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      maxLength: 1,
                      style: theme.textTheme.titleLarge,
                      decoration: InputDecoration(
                        counterText: '',
                        hintText: '${i + 1}',
                        filled: true,
                        fillColor: theme.colorScheme.surface,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: theme.colorScheme.outline),
                        ),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 16),
              const Center(
                child: AppBadge(
                  label: 'លេខកូដសាកល្បង: 123456',
                  variant: AppBadgeVariant.info,
                  icon: Icons.sms_outlined,
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: TextButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('បានផ្ញើកូដ OTP ម្តងទៀត')),
                    );
                  },
                  child: const Text('ផ្ញើម្តងទៀត (00:45)'),
                ),
              ),
              const SizedBox(height: 24),
              AppButton(
                label: 'បញ្ជាក់',
                isLoading: _isLoading,
                onPressed: _verifyAndContinue,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
