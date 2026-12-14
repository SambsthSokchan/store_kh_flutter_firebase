import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

enum AppBadgeVariant { success, warning, error, info, neutral }

/// Pill status badge matching the Stitch `badge` pattern.
class AppBadge extends StatelessWidget {
  const AppBadge({
    required this.label,
    this.variant = AppBadgeVariant.neutral,
    this.icon,
    this.showDot = false,
    super.key,
  });

  final String label;
  final AppBadgeVariant variant;
  final IconData? icon;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final (bg, fg) = switch (variant) {
      AppBadgeVariant.success => (
        isDark ? const Color(0xFF064E3B) : AppColors.brandEmeraldTint,
        isDark ? AppColors.darkSuccess : AppColors.brandEmeraldDark,
      ),
      AppBadgeVariant.warning => (
        isDark ? const Color(0xFF78350F) : AppColors.statusPendingTint,
        isDark ? AppColors.darkWarning : const Color(0xFFB45309),
      ),
      AppBadgeVariant.error => (
        isDark ? const Color(0xFF7F1D1D) : AppColors.statusUnpaidTint,
        isDark ? AppColors.darkError : AppColors.statusUnpaid,
      ),
      AppBadgeVariant.info => (
        isDark ? const Color(0xFF1E3A8A) : AppColors.warehouseBlueTint,
        isDark ? AppColors.darkSecondary : AppColors.warehouseBlue,
      ),
      AppBadgeVariant.neutral => (
        isDark ? AppColors.darkSurfaceVariant : AppColors.lightSurfaceVariant,
        isDark
            ? AppColors.darkOnSurfaceVariant
            : AppColors.lightOnSurfaceVariant,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(9999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
          ] else if (icon != null) ...[
            Icon(icon, size: 14, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(color: fg, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
