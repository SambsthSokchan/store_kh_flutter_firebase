import 'package:material_ui/material_ui.dart';

import '../../../../core/services/firebase/firestore_repositories.dart';
import '../../../../core/services/firebase/session_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/widgets.dart';

Future<void> showCreatePromoCodeModal(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _CreatePromoCodeModalBody(),
  );
}

class _CreatePromoCodeModalBody extends StatefulWidget {
  const _CreatePromoCodeModalBody();

  @override
  State<_CreatePromoCodeModalBody> createState() =>
      _CreatePromoCodeModalBodyState();
}

class _CreatePromoCodeModalBodyState extends State<_CreatePromoCodeModalBody> {
  final _codeController = TextEditingController(text: 'STOCKKH50');
  final _valueController = TextEditingController(text: '50');
  final _maxUsesController = TextEditingController(text: '100');
  final _expiryController = TextEditingController(text: '31 ធ្នូ 2026');
  String _discountType = 'percent';
  String _plan = 'Pro';

  @override
  void dispose() {
    _codeController.dispose();
    _valueController.dispose();
    _maxUsesController.dispose();
    _expiryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = AppTheme.emeraldLight();
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Theme(
      data: dark,
      child: Builder(
        builder: (context) {
          final theme = Theme.of(context);
          return Container(
            padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottomInset),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'បង្កើតកូដប្រូម៉ូសិនថ្មី',
                        style: theme.textTheme.titleLarge,
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: AppInputField(
                          label: 'លេខកូដ',
                          controller: _codeController,
                        ),
                      ),
                      const SizedBox(width: 8),
                      AppButton(
                        label: 'បង្កើតស្វ័យប្រវត្តិ',
                        variant: AppButtonVariant.secondary,
                        isFullWidth: false,
                        onPressed: () {
                          setState(() {
                            _codeController.text =
                                'KH${DateTime.now().millisecond}';
                          });
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text('ប្រភេទបញ្ចុះតម្លៃ', style: theme.textTheme.labelLarge),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: ChoiceChip(
                          label: const Center(child: Text('បញ្ចុះភាគរយ (%)')),
                          selected: _discountType == 'percent',
                          onSelected: (_) =>
                              setState(() => _discountType = 'percent'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ChoiceChip(
                          label: const Center(child: Text('ឥតគិតថ្លៃ (ខែ)')),
                          selected: _discountType == 'months',
                          onSelected: (_) =>
                              setState(() => _discountType = 'months'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  AppInputField(
                    label: 'តម្លៃបញ្ចុះ',
                    controller: _valueController,
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 12),
                  Text('គម្រោងអនុវត្ត', style: theme.textTheme.labelLarge),
                  const SizedBox(height: 8),
                  Row(
                    children: ['Starter', 'Pro'].map((p) {
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Center(child: Text(p)),
                            selected: _plan == p,
                            onSelected: (_) => setState(() => _plan = p),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: AppInputField(
                          label: 'ចំនួនប្រើប្រាស់អតិបរមា',
                          controller: _maxUsesController,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: AppInputField(
                          label: 'ថ្ងៃផុតកំណត់',
                          controller: _expiryController,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  AppButton(
                    label: 'រក្សាទុក និងបើកដំណើរការ',
                    onPressed: () async {
                      final session = SessionService();
                      if (session.isFirebaseReady) {
                        await SuperAdminRepository().createPromo(
                          code: _codeController.text.trim(),
                          discountType: _discountType,
                          value: num.tryParse(_valueController.text) ?? 50,
                          plan: _plan,
                          maxUses: int.tryParse(_maxUsesController.text) ?? 100,
                          expiresAt: DateTime.now().add(const Duration(days: 30)),
                        );
                      }
                      if (!context.mounted) return;
                      Navigator.of(context).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('បានបង្កើតកូដប្រូម៉ូសិនថ្មី'),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
