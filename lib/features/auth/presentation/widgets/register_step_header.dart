import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';

class RegisterStepHeader extends StatelessWidget {
  const RegisterStepHeader({
    required this.currentStep,
    super.key,
  });

  final int currentStep; // 1, 2, or 3

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final steps = ['១. គណនី', '២. កូដ OTP', '៣. ដំឡើងហាង'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: List.generate(3, (index) {
            final stepNum = index + 1;
            final active = stepNum <= currentStep;
            return Expanded(
              child: Container(
                height: 6,
                margin: EdgeInsets.only(right: index < 2 ? 6 : 0),
                decoration: BoxDecoration(
                  color: active ? AppColors.brandEmerald : theme.colorScheme.outline,
                  borderRadius: BorderRadius.circular(9999),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(3, (index) {
            final stepNum = index + 1;
            final isCurrent = stepNum == currentStep;
            return Text(
              steps[index],
              style: theme.textTheme.labelSmall?.copyWith(
                color: isCurrent ? AppColors.brandEmeraldDark : theme.colorScheme.onSurfaceVariant,
                fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
              ),
            );
          }),
        ),
      ],
    );
  }
}
