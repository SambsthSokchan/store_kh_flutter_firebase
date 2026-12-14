import 'package:material_ui/material_ui.dart';

/// Color tokens matching the Stock KH Stitch design system.
abstract final class AppColors {
  // Brand & Role Accents
  static const Color brandEmerald = Color(0xFF10B981);
  static const Color brandEmeraldDark = Color(0xFF059669);
  static const Color brandEmeraldTint = Color(0xFFECFDF5);

  static const Color warehouseBlue = Color(0xFF2563EB);
  static const Color warehouseBlueDark = Color(0xFF1D4ED8);
  static const Color warehouseBlueTint = Color(0xFFEFF6FF);

  // Semantic Status
  static const Color statusPaid = Color(0xFF10B981);
  static const Color statusPending = Color(0xFFF59E0B);
  static const Color statusPendingTint = Color(0xFFFEF3C7);
  static const Color statusUnpaid = Color(0xFFEF4444);
  static const Color statusUnpaidTint = Color(0xFFFEE2E2);

  // Light Mode Palette (Owner, Sales Staff, Stock Keeper, Auth)
  static const Color lightPrimary = Color(0xFF006C49);
  static const Color lightBackground = Color(0xFFF8FAFC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFF1F5F9);
  static const Color lightOnBackground = Color(0xFF0F172A);
  static const Color lightOnSurfaceVariant = Color(0xFF627188);
  static const Color lightOutline = Color(0xFFE2E8F0);

  // Dark Slate Palette (Super Admin)
  static const Color darkPrimary = Color(0xFF4EDEA3);
  static const Color darkSecondary = Color(0xFF8CA8FF);
  static const Color darkBackground = Color(0xFF0F172A);
  static const Color darkSurface = Color(0xFF1E293B);
  static const Color darkSurfaceVariant = Color(0xFF334155);
  static const Color darkOnBackground = Color(0xFFF8FAFC);
  static const Color darkOnSurfaceVariant = Color(0xFF9FACBF);
  static const Color darkOutline = Color(0xFF334155);
  static const Color darkError = Color(0xFFF87171);
  static const Color darkWarning = Color(0xFFFBBF24);
  static const Color darkSuccess = Color(0xFF34D399);
}
